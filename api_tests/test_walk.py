"""Walking detection: random forest on GPS speed + phone sensor features."""
import json
from datetime import datetime, timedelta
from pathlib import Path

from _lib.walk_features import features
from classify_trip import classify, handle

DATA = Path(__file__).resolve().parents[1] / "assets" / "data"


def load(name):
    return json.loads((DATA / name).read_text(encoding="utf-8"))


def speed_up(points, factor):
    t0 = datetime.fromisoformat(points[0]["t"])
    out = []
    for p in points:
        dt = (datetime.fromisoformat(p["t"]) - t0) / factor
        out.append({**p, "t": (t0 + dt).isoformat()})
    return out


def test_features_order_and_walk_speed():
    x = features(load("gps_walk.json"), 2.5, 112)
    assert len(x) == 5
    assert 2.5 <= x[0] <= 6  # mean km/h
    assert x[1] >= x[0]  # max >= mean
    assert x[3:] == [2.5, 112.0]


def test_walk_fixture_passes():
    r = classify(load("gps_walk.json"), accel_var=2.5, cadence_spm=112)
    assert r["label"] == "walk"
    assert r["p_walk"] >= 0.8
    assert r["mean_kmh"] <= 7
    assert r["verdict"] == "pass"


def test_bus_trace_is_vehicle_and_rejected():
    r = classify(load("gps_bus_trip.json"), accel_var=0.4, cadence_spm=5)
    assert r["label"] == "vehicle"
    assert r["verdict"] == "reject"


def test_walk_sped_up_to_12_kmh_is_rejected():
    walk = load("gps_walk.json")
    mean = features(walk, 2.5, 112)[0]
    fast = speed_up(walk, 12 / mean)
    r = classify(fast, accel_var=2.5, cadence_spm=112)
    assert abs(r["mean_kmh"] - 12) < 0.5
    assert r["verdict"] == "reject"


def test_handler_body():
    r = handle({"points": load("gps_walk.json"), "accel_var": 2.5,
                "cadence_spm": 112})
    assert r["verdict"] == "pass"
