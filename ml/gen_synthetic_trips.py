"""Generate 600 labelled SYNTHETIC trips for the demo walking classifier.

The data is synthetic, made for the competition demo only; it is not real
sensor data. Ranges:
  walk    3-6 km/h,   cadence 90-125 steps/min, phone accel variance high
  scooter 20-45 km/h, cadence 0-20,             accel variance low
  bus     10-35 km/h, smooth or with stops, cadence 0-20, accel var low
Output: ml/data/trips.json  [{"label": "walk"|"vehicle", "x": [5 features]}]
"""
import json
import math
import random
import sys
from datetime import datetime, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "api"))
from _lib.walk_features import features  # noqa: E402

N_PER_KIND = 200
STEP_S = 15
START = datetime.fromisoformat("2026-12-17T08:00:00+08:00")


def trace(speeds_kmh, rng):
    """Points heading roughly north with ~4 m GPS noise."""
    lat, lng = 24.17, 120.64
    t = START
    pts = []
    heading = rng.uniform(0, 2 * math.pi)
    for v in [0.0] + speeds_kmh:
        d = v / 3.6 * STEP_S
        heading += rng.gauss(0, 0.2)
        lat += d * math.cos(heading) / 111_320
        lng += d * math.sin(heading) / (111_320 * math.cos(math.radians(lat)))
        noise = lambda: rng.gauss(0, 4) / 111_320  # noqa: E731
        pts.append({"lat": lat + noise(), "lng": lng + noise(),
                    "t": t.isoformat()})
        t += timedelta(seconds=STEP_S)
    return pts


def walk(rng):
    base = rng.uniform(3, 6)
    n = rng.randint(15, 40)
    speeds = [max(0.5, rng.gauss(base, 0.6)) for _ in range(n)]
    return trace(speeds, rng), rng.uniform(1.2, 4.0), rng.uniform(90, 125)


def scooter(rng):
    base = rng.uniform(20, 45)
    n = rng.randint(15, 40)
    speeds = [max(0, rng.gauss(base, 5)) for _ in range(n)]
    return trace(speeds, rng), rng.uniform(0.05, 1.0), rng.uniform(0, 20)


def bus(rng):
    base = rng.uniform(10, 35)
    n = rng.randint(20, 50)
    speeds = []
    sd = max(1.0, 0.15 * base)  # slow city traffic is smooth too
    while len(speeds) < n:
        speeds += [max(0, rng.gauss(base, sd)) for _ in range(rng.randint(3, 8))]
        if rng.random() < 0.6:
            speeds += [0.0] * rng.randint(1, 3)  # stop
    return trace(speeds[:n], rng), rng.uniform(0.05, 1.0), rng.uniform(0, 20)


def main():
    rng = random.Random(42)
    rows = []
    for make, label in ((walk, "walk"), (scooter, "vehicle"), (bus, "vehicle")):
        for _ in range(N_PER_KIND):
            pts, accel, cadence = make(rng)
            rows.append({"label": label, "x": features(pts, accel, cadence)})
    out = ROOT / "ml" / "data" / "trips.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(rows), encoding="utf-8")
    print(f"wrote {len(rows)} synthetic trips to {out.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
