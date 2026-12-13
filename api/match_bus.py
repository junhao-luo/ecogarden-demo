"""POST /api/match_bus {"user": [...], "buses": {...}?} -> match result.

Without "buses", the bundled demo positions (assets/data/bus_positions.json)
are used. Live TDX positions are an optional later task.
"""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from _lib.bus_match import match_bus  # noqa: E402

_NAME = Path("assets") / "data" / "bus_positions.json"


def _bundled_buses() -> dict:
    for root in (Path(__file__).resolve().parents[1], Path.cwd()):
        f = root / _NAME
        if f.exists():
            return json.loads(f.read_text(encoding="utf-8"))
    raise FileNotFoundError(str(_NAME))


def handle(body: dict) -> dict:
    user = body.get("user")
    if not isinstance(user, list):
        raise ValueError("user must be a list of {lat, lng, t}")
    buses = body.get("buses") or _bundled_buses()
    return match_bus(user, buses)


class handler(BaseHTTPRequestHandler):
    def _send(self, status: int, payload: dict):
        data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        try:
            length = int(self.headers.get("Content-Length", 0))
            body = json.loads(self.rfile.read(length) or b"{}")
            self._send(200, handle(body))
        except (ValueError, KeyError, TypeError) as e:
            self._send(400, {"error": str(e)})
