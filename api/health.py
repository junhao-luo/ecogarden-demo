"""Health check endpoint: GET /api/health -> {"ok": true}."""
import json
from http.server import BaseHTTPRequestHandler


def health_payload() -> dict:
    return {"ok": True}


class handler(BaseHTTPRequestHandler):
    def do_GET(self):
        body = json.dumps(health_payload()).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
