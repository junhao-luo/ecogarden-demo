"""Bus ride verification: user GPS vs bus positions (SPEC 3.4)."""
import json
import math
from datetime import datetime, timedelta
from pathlib import Path

from _lib.bus_match import match_bus
from _lib.geo import haversine_m
from match_bus import handle

DATA = Path(__file__).resolve().parents[1] / "assets" / "data"


def load(name):
    return json.loads((DATA / name).read_text(encoding="utf-8"))


def shift_east(points, metres):
    out = []
    for p in points:
        dlng = metres / (111_320 * math.cos(math.radians(p["lat"])))
        out.append({**p, "lng": p["lng"] + dlng})
    return out


def test_haversine_one_degree_lat_is_about_111_km():
    assert abs(haversine_m((24.0, 120.0), (25.0, 120.0)) - 111_195) < 50


def test_bus_trip_matches_bus_25():
    r = match_bus(load("gps_bus_trip.json"), load("bus_positions.json"))
    assert r["matched"] is True
    assert r["bus_id"] == "DEMO-25-01"
    assert r["run"] >= 3
    assert r["max_dist_m"] <= 50
    assert r["reason"] == "GPS 軌跡與 25路（示意）公車連續 3 點相符"


def test_trace_400_m_east_fails():
    user = shift_east(load("gps_bus_trip.json"), 400)
    r = match_bus(user, load("bus_positions.json"))
    assert r["matched"] is False
    assert r["reason"] == "GPS 軌跡與附近公車不符"


def test_only_two_close_points_fail():
    user = load("gps_bus_trip.json")
    far = shift_east(user, 400)
    trace = user[:2] + far[2:]
    r = match_bus(trace, load("bus_positions.json"))
    assert r["matched"] is False
    assert r["run"] == 2


def test_points_90_s_from_every_bus_position_are_ignored():
    bus = load("bus_positions.json")["DEMO-25-01"]
    positions = bus["positions"][:5]
    user = []
    for p in positions:
        t = datetime.fromisoformat(p["t"]) + timedelta(seconds=90)
        user.append({**p, "t": t.isoformat()})
    # Only these 5 bus samples exist; user points are 90 s after each.
    only = {"DEMO-25-01": {"route": bus["route"], "positions": positions[:1]}}
    r = match_bus(user, only)
    assert r["matched"] is False
    assert r["run"] == 0


def test_handler_uses_bundled_buses_when_missing():
    r = handle({"user": load("gps_bus_trip.json")})
    assert r["matched"] is True
    assert r["bus_id"] == "DEMO-25-01"
