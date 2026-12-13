"""POST /api/photo_hash {"image_b64": str, "recent": [hex, ...]}.

Returns {"hash", "duplicate"}. The image is hashed in memory and dropped;
the client keeps only the hash.
"""
import base64
import binascii
import json
import os
import sys
from http.server import BaseHTTPRequestHandler

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from _lib.phash_store import is_duplicate, phash_hex  # noqa: E402


def handle(body: dict) -> dict:
    data = base64.b64decode(body["image_b64"], validate=True)
    recent = [h for h in body.get("recent") or [] if isinstance(h, str)]
    h = phash_hex(data)
    return {"hash": h, "duplicate": is_duplicate(h, recent)}


class handler(BaseHTTPRequestHandler):
    def _send(self, status: int, payload: dict):
        data = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        try:
            length = int(self.headers.get("Content-Length", 0))
            body = json.loads(self.rfile.read(length) or b"{}")
            self._send(200, handle(body))
        except (ValueError, KeyError, TypeError, binascii.Error, OSError) as e:
            self._send(400, {"error": str(e)})
