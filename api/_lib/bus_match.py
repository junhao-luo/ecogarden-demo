"""Match a user's GPS trace to one bus (SPEC 3.4: 3 points within 50 m)."""
from datetime import datetime

from .geo import haversine_m


def _ts(point: dict) -> float:
    return datetime.fromisoformat(point["t"]).timestamp()


def _run_for_bus(user, positions, max_dist_m, max_dt_s):
    """Longest consecutive run of close points, and the worst distance in it."""
    bus = [(_ts(p), p) for p in positions]
    best_run, best_max = 0, None
    run, run_max = 0, 0.0
    for u in user:
        ut = _ts(u)
        nearest = min(bus, key=lambda b: abs(b[0] - ut), default=None)
        dist = None
        if nearest is not None and abs(nearest[0] - ut) <= max_dt_s:
            p = nearest[1]
            dist = haversine_m((u["lat"], u["lng"]), (p["lat"], p["lng"]))
        if dist is not None and dist <= max_dist_m:
            run += 1
            run_max = max(run_max, dist)
            if run > best_run:
                best_run, best_max = run, run_max
        else:
            run, run_max = 0, 0.0
    return best_run, best_max


def match_bus(user: list[dict], buses: dict[str, dict], max_dist_m=50,
              max_dt_s=60, need=3) -> dict:
    best_id, best_run, best_max = None, 0, None
    for bus_id, bus in buses.items():
        run, worst = _run_for_bus(user, bus.get("positions", []), max_dist_m,
                                  max_dt_s)
        if run > best_run:
            best_id, best_run, best_max = bus_id, run, worst
    matched = best_run >= need
    if matched:
        route = buses[best_id].get("route", best_id)
        reason = f"GPS 軌跡與 {route}公車連續 {need} 點相符"
    else:
        reason = "GPS 軌跡與附近公車不符"
    return {
        "matched": matched,
        "bus_id": best_id,
        "run": best_run,
        "max_dist_m": round(best_max, 1) if best_max is not None else None,
        "reason": reason,
    }
