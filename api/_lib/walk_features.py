"""Trip features for the walking classifier (shared by training and API)."""
import statistics
from datetime import datetime

from .geo import haversine_m


def segment_speeds_kmh(points: list[dict]) -> list[float]:
    speeds = []
    for a, b in zip(points, points[1:]):
        dt = (datetime.fromisoformat(b["t"]) - datetime.fromisoformat(a["t"])).total_seconds()
        if dt <= 0:
            continue
        d = haversine_m((a["lat"], a["lng"]), (b["lat"], b["lng"]))
        speeds.append(d / dt * 3.6)
    return speeds


def features(points: list[dict], accel_var: float, cadence_spm: float) -> list[float]:
    """[mean_kmh, max_kmh, std_kmh, accel_var, cadence_spm], in that order."""
    s = segment_speeds_kmh(points)
    if not s:
        return [0.0, 0.0, 0.0, float(accel_var), float(cadence_spm)]
    return [
        statistics.fmean(s),
        max(s),
        statistics.pstdev(s),
        float(accel_var),
        float(cadence_spm),
    ]
