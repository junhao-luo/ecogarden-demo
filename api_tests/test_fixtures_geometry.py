"""Properties of the scripted-day fixtures promised by the plan (Task 3)."""
import json
import math
from datetime import datetime
from pathlib import Path

DATA = Path(__file__).resolve().parents[1] / "assets" / "data"


def load(name):
    return json.loads((DATA / name).read_text(encoding="utf-8"))


def metres(a, b):
    r = 6_371_000
    p1, p2 = math.radians(a["lat"]), math.radians(b["lat"])
    dp = p2 - p1
    dl = math.radians(b["lng"] - a["lng"])
    h = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(h))


def by_time(points):
    return {p["t"]: p for p in points}


def test_stops_named_as_in_plan():
    names = [s["name"] for s in load("stops.json")]
    assert names == ["西屯宿舍站（示意）", "逢甲大學站"]


def test_user_bus_trace_stays_within_20_m_of_bus_25():
    bus = by_time(load("bus_positions.json")["DEMO-25-01"]["positions"])
    user = load("gps_bus_trip.json")
    assert len(user) >= 3
    for p in user:
        assert metres(p, bus[p["t"]]) <= 20


def test_distractor_bus_runs_300_to_600_m_away():
    buses = load("bus_positions.json")
    b25 = by_time(buses["DEMO-25-01"]["positions"])
    for p in buses["DEMO-35-02"]["positions"]:
        assert 300 <= metres(p, b25[p["t"]]) <= 600


def test_bus_runs_0820_to_0834_every_20_s():
    pos = load("bus_positions.json")["DEMO-25-01"]["positions"]
    assert pos[0]["t"].startswith("2026-12-17T08:20:00")
    assert pos[-1]["t"].startswith("2026-12-17T08:34:00")
    t = [datetime.fromisoformat(p["t"]) for p in pos]
    assert all((b - a).total_seconds() == 20 for a, b in zip(t, t[1:]))


def test_walk_is_about_450_m_at_walking_speed():
    walk = load("gps_walk.json")
    dist = sum(metres(a, b) for a, b in zip(walk, walk[1:]))
    secs = (datetime.fromisoformat(walk[-1]["t"]) - datetime.fromisoformat(walk[0]["t"])).total_seconds()
    kmh = dist / secs * 3.6
    assert walk[0]["t"].startswith("2026-12-17T08:34")
    assert walk[-1]["t"].startswith("2026-12-17T08:42")
    assert 400 <= dist <= 500, dist
    assert 3.4 <= kmh <= 4.6, kmh
