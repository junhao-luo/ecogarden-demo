"""Generate the demo fixtures for the scripted day (all data is illustrative / 示意).

Writes into assets/data/:
  stops.json          bus stops used by the stop-sign check
  bus_positions.json  positions of two demo buses every 20 s
  gps_bus_trip.json   the user's GPS trace while riding bus 25 (with noise)
  gps_walk.json       the user's walk from the FCU stop to the classroom
  route_options.json  the four options for the 08:10 route comparison

Run:  python3 tools/gen_fixtures.py
"""
import json
import math
import random
from datetime import datetime, timedelta
from pathlib import Path

random.seed(42)
OUT = Path(__file__).resolve().parent.parent / "assets" / "data"
DAY = datetime(2026, 12, 17)

DORM = (24.1588, 120.6612)
DORM_STOP = (24.1597, 120.6601)
FCU_STOP = (24.1789, 120.6474)
CLASSROOM = (24.1797, 120.6463)
# Walk from the FCU stop round the campus edge to 資電館, about 450 m (示意)
WALK_PATH = [FCU_STOP, (24.1805, 120.6474), (24.1805, 120.6455), CLASSROOM]
# Bus 25 path (illustrative): dorm stop -> two turns -> FCU stop
BUS25_PATH = [DORM_STOP, (24.1650, 120.6560), (24.1720, 120.6530), FCU_STOP]
# Distractor bus 35 on a parallel road ~400 m east
BUS35_PATH = [(24.1590, 120.6650), (24.1660, 120.6605), (24.1735, 120.6575), (24.1800, 120.6520)]


def iso(t: datetime) -> str:
    return t.strftime("%Y-%m-%dT%H:%M:%S+08:00")


def lerp_path(path, frac):
    seg = [math.dist(path[i], path[i + 1]) for i in range(len(path) - 1)]
    total = sum(seg)
    d = frac * total
    for i, s in enumerate(seg):
        if d <= s or i == len(seg) - 1:
            f = 0 if s == 0 else min(d / s, 1)
            a, b = path[i], path[i + 1]
            return (a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f)
        d -= s
    return path[-1]


def jitter(p, metres):
    """Move p by a random offset of at most `metres` in any direction."""
    r = metres * math.sqrt(random.random())
    a = random.uniform(0, 2 * math.pi)
    dlat = r * math.cos(a) / 111_000
    dlng = r * math.sin(a) / (111_000 * math.cos(math.radians(p[0])))
    return (p[0] + dlat, p[1] + dlng)


def track(path, start, end, step_s, noise_m=0.0):
    pts, n = [], int((end - start).total_seconds() // step_s)
    for i in range(n + 1):
        t = start + timedelta(seconds=i * step_s)
        p = lerp_path(path, i / n)
        if noise_m:
            p = jitter(p, noise_m)
        pts.append({"lat": round(p[0], 6), "lng": round(p[1], 6), "t": iso(t)})
    return pts


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    ride_start, ride_end = DAY.replace(hour=8, minute=20), DAY.replace(hour=8, minute=34)

    stops = [
        {"name": "西屯宿舍站（示意）", "lat": DORM_STOP[0], "lng": DORM_STOP[1], "routes": ["25"]},
        {"name": "逢甲大學站", "lat": FCU_STOP[0], "lng": FCU_STOP[1], "routes": ["25", "28", "35", "79"]},
    ]
    buses = {
        "DEMO-25-01": {"route": "25路（示意）", "positions": track(BUS25_PATH, ride_start, ride_end, 20)},
        "DEMO-35-02": {"route": "35路（示意）", "positions": track(BUS35_PATH, ride_start, ride_end, 20)},
    }
    user_bus = track(BUS25_PATH, ride_start, ride_end, 20, noise_m=15)
    walk = track(WALK_PATH, DAY.replace(hour=8, minute=34), DAY.replace(hour=8, minute=42), 15, noise_m=3)

    options = {
        "origin": "宿舍（示意）", "destination": "資電館", "weather": "小雨",
        "options": [
            {"mode": "walk", "minutes": 40, "km": 2.7},
            {"mode": "bus", "minutes": 24, "km": 3.4, "busRoute": "25路（示意）",
             "timetable": ["08:08", "08:20", "08:32"], "rideMinutes": 14, "walkToStopMinutes": 4},
            {"mode": "youbike", "minutes": 16, "km": 3.0, "bikesAvailable": 3, "docksFree": 12},
            {"mode": "scooter", "minutes": 11, "km": 3.2},
        ],
    }

    files = {
        "stops.json": stops,
        "bus_positions.json": buses,
        "gps_bus_trip.json": user_bus,
        "gps_walk.json": walk,
        "route_options.json": options,
    }
    for name, data in files.items():
        (OUT / name).write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
        print("wrote", OUT / name)


if __name__ == "__main__":
    main()
