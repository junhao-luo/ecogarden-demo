"""Live Taichung bus data from TDX (https://tdx.transportdata.tw).

Free 基礎會員 plan: 5 calls per minute per key and a small monthly quota,
so the token is cached for its lifetime and every query for 20 s.
Keys come from env TDX_CLIENT_ID / TDX_CLIENT_SECRET (Vercel env vars).
"""
import gzip
import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request

TOKEN_URL = (
    "https://tdx.transportdata.tw/auth/realms/TDXConnect/protocol/"
    "openid-connect/token")
API_BASE = "https://tdx.transportdata.tw/api/basic"
CITY = "Taichung"
CACHE_S = 20


class TdxError(RuntimeError):
    pass


def _urllib_http(method, url, headers=None, data=None):
    req = urllib.request.Request(url, data=data, method=method,
                                 headers=headers or {})
    try:
        with urllib.request.urlopen(req, timeout=8) as r:
            body = r.read()
            if r.headers.get("Content-Encoding") == "gzip":
                body = gzip.decompress(body)
            return r.status, body
    except urllib.error.HTTPError as e:
        return e.code, e.read()


def has_keys() -> bool:
    return bool(os.environ.get("TDX_CLIENT_ID")
                and os.environ.get("TDX_CLIENT_SECRET"))


class TdxClient:
    def __init__(self, http=_urllib_http, clock=time.time):
        self._http = http
        self._clock = clock
        self._token = None
        self._token_until = 0.0
        self._cache = {}

    def _get_token(self) -> str:
        if self._token and self._clock() < self._token_until:
            return self._token
        data = urllib.parse.urlencode({
            "grant_type": "client_credentials",
            "client_id": os.environ["TDX_CLIENT_ID"],
            "client_secret": os.environ["TDX_CLIENT_SECRET"],
        }).encode()
        status, body = self._http(
            "POST", TOKEN_URL,
            {"content-type": "application/x-www-form-urlencoded"}, data)
        if status != 200:
            raise TdxError(f"TDX token {status}")
        j = json.loads(body)
        self._token = j["access_token"]
        # Refresh a minute early.
        self._token_until = self._clock() + int(j.get("expires_in", 3600)) - 60
        return self._token

    def _get(self, path: str, params: dict):
        query = urllib.parse.urlencode({**params, "$format": "JSON"},
                                       safe="$(),")
        url = f"{API_BASE}{path}?{query}"
        hit = self._cache.get(url)
        if hit and self._clock() - hit[0] < CACHE_S:
            return hit[1]
        status, body = self._http("GET", url, {
            "authorization": f"Bearer {self._get_token()}",
            "Accept-Encoding": "gzip",
        })
        if status == 429:
            if hit:  # rate-limited: serve the last answer
                return hit[1]
            raise TdxError("TDX 呼叫次數已達上限，請稍後再試")
        if status != 200:
            raise TdxError(f"TDX {status}")
        data = json.loads(body)
        self._cache[url] = (self._clock(), data)
        return data

    def live_buses(self, route: str) -> dict:
        """Current positions in bus_positions.json shape, keyed by plate."""
        rows = self._get(
            f"/v2/Bus/RealTimeByFrequency/City/{CITY}/"
            f"{urllib.parse.quote(route)}",
            {"$select": "PlateNumb,RouteName,Direction,BusPosition,GPSTime"})
        buses = {}
        for r in rows if isinstance(rows, list) else []:
            if (r.get("RouteName") or {}).get("Zh_tw") != route:
                continue
            pos = r.get("BusPosition") or {}
            if "PositionLat" not in pos:
                continue
            buses[r["PlateNumb"]] = {
                "route": f"{route}路",
                "direction": r.get("Direction"),
                "positions": [{"lat": pos["PositionLat"],
                               "lng": pos["PositionLon"],
                               "t": r["GPSTime"]}],
            }
        return buses

    def nearby_stops(self, lat: float, lng: float, radius_m: int = 300):
        rows = self._get(
            f"/v2/Bus/Stop/City/{CITY}",
            {"$select": "StopName,StopPosition",
             "$spatialFilter": f"nearby({lat},{lng},{int(radius_m)})"})
        seen, out = set(), []
        for r in rows if isinstance(rows, list) else []:
            name = (r.get("StopName") or {}).get("Zh_tw")
            pos = r.get("StopPosition") or {}
            if not name or name in seen:
                continue
            seen.add(name)
            out.append({"name": name, "lat": pos.get("PositionLat"),
                        "lng": pos.get("PositionLon")})
        return out
