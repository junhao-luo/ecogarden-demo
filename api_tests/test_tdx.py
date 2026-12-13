"""Live TDX bus data: token cache, response mapping, rate-limit cache."""
import json

import pytest

from _lib import tdx
from bus_live import handle


class FakeHttp:
    """Records requests and answers from a table keyed by URL prefix."""

    def __init__(self, answers):
        self.answers = answers
        self.calls = []

    def __call__(self, method, url, headers=None, data=None):
        self.calls.append((method, url))
        for prefix, body in self.answers.items():
            if url.startswith(prefix):
                return 200, json.dumps(body).encode()
        return 404, b"{}"


TOKEN = {"access_token": "tok", "expires_in": 86400, "token_type": "Bearer"}
A1 = [
    {"PlateNumb": "KKA-1234", "RouteName": {"Zh_tw": "25", "En": "25"},
     "Direction": 0,
     "BusPosition": {"PositionLat": 24.1791, "PositionLon": 120.6475},
     "GPSTime": "2026-12-14T08:21:00+08:00"},
    {"PlateNumb": "KKA-9999", "RouteName": {"Zh_tw": "25副", "En": "25A"},
     "Direction": 1,
     "BusPosition": {"PositionLat": 24.10, "PositionLon": 120.60},
     "GPSTime": "2026-12-14T08:21:05+08:00"},
]
STOPS = [
    {"StopUID": "TXG1", "StopName": {"Zh_tw": "逢甲大學", "En": "FCU"},
     "StopPosition": {"PositionLat": 24.1789, "PositionLon": 120.6474}},
]


@pytest.fixture
def client(monkeypatch):
    monkeypatch.setenv("TDX_CLIENT_ID", "id")
    monkeypatch.setenv("TDX_CLIENT_SECRET", "secret")
    http = FakeHttp({
        tdx.TOKEN_URL: TOKEN,
        tdx.API_BASE + "/v2/Bus/RealTimeByFrequency/City/Taichung/25": A1,
        tdx.API_BASE + "/v2/Bus/Stop/City/Taichung": STOPS,
    })
    c = tdx.TdxClient(http=http, clock=lambda: 1000.0)
    return c, http


def test_live_buses_maps_to_bus_positions_shape(client):
    c, _ = client
    buses = c.live_buses("25")
    assert list(buses) == ["KKA-1234"]  # 25副 is a different route
    bus = buses["KKA-1234"]
    assert bus["route"] == "25路"
    assert bus["positions"] == [
        {"lat": 24.1791, "lng": 120.6475, "t": "2026-12-14T08:21:00+08:00"}]


def test_token_is_fetched_once_and_reused(client):
    c, http = client
    c.live_buses("25")
    c.nearby_stops(24.1789, 120.6474)
    token_calls = [u for _, u in http.calls if u == tdx.TOKEN_URL]
    assert len(token_calls) == 1


def test_same_query_within_20_s_is_served_from_cache(client):
    c, http = client
    c.live_buses("25")
    c.live_buses("25")
    api_calls = [u for _, u in http.calls if "RealTime" in u]
    assert len(api_calls) == 1


def test_nearby_stops_uses_spatial_filter(client):
    c, http = client
    stops = c.nearby_stops(24.1789, 120.6474, radius_m=300)
    assert stops == [{"name": "逢甲大學", "lat": 24.1789, "lng": 120.6474}]
    url = [u for _, u in http.calls if "/Stop/" in u][0]
    assert "nearby" in url and "300" in url


def test_without_keys_the_api_says_so(monkeypatch):
    monkeypatch.delenv("TDX_CLIENT_ID", raising=False)
    monkeypatch.delenv("TDX_CLIENT_SECRET", raising=False)
    status, body = handle({"route": "25"}, client=None)
    assert status == 503
    assert body["error"] == "TDX 金鑰未設定"


def test_handler_returns_live_buses(client):
    c, _ = client
    status, body = handle({"route": "25"}, client=c)
    assert status == 200
    assert body["source"] == "tdx"
    assert "KKA-1234" in body["buses"]
