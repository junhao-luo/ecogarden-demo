import json
from pathlib import Path

from health import health_payload

DATA = Path(__file__).resolve().parents[1] / "assets" / "data"


def test_health_payload_is_ok():
    assert health_payload() == {"ok": True}


def test_bundled_fixtures_are_valid_json():
    files = sorted(DATA.glob("*.json"))
    assert files, "expected fixtures in assets/data"
    for f in files:
        json.loads(f.read_text(encoding="utf-8"))
