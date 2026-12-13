"""GET /api/bus_live?route=25          -> live buses on a Taichung route
   GET /api/bus_live?lat=..&lng=..     -> bus stops within 300 m

Live data from TDX; answers 503 when the keys are not configured so the
app falls back to the recorded 示意 data.
"""
import json
import os
import sys
import urllib.parse
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from _lib import tdx  # noqa: E402

_client = None  # reused across requests on a warm instance


def _default_client():
    global _client
    if _client is None:
        _client = tdx.TdxClient()
    return _client


def handle(params: dict, client="default"):
    if not tdx.has_keys():
        return 503, {"error": "TDX 金鑰未設定"}
    c = _default_client() if client == "default" else client
    now = datetime.now(timezone.utc).isoformat()
    try:
        if "lat" in params and "lng" in params:
            stops = c.nearby_stops(float(params["lat"]), float(params["lng"]),
                                   int(params.get("radius", 300)))
            return 200, {"source": "tdx", "stops": stops, "fetched_at": now}
        route = params.get("route", "25")
        return 200, {"source": "tdx", "route": route,
                     "buses": c.live_buses(route), "fetched_at": now}
    except ValueError as e:
        return 400, {"error": str(e)}
    except tdx.TdxError as e:
        return 502, {"error": str(e)}


class handler(BaseHTTPRequestHandler):
    def do_GET(self):
        q = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query)
        status, body = handle({k: v[0] for k, v in q.items()})
        data = json.dumps(body, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)
