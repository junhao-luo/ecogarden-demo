"""Duplicate-photo check: perceptual hash only, the server keeps nothing."""
import base64
import io
from pathlib import Path

from PIL import Image

from _lib.phash_store import is_duplicate, phash_hex
from photo_hash import handle

PHOTOS = Path(__file__).resolve().parents[1] / "assets" / "photos"


def photo(name):
    return (PHOTOS / name).read_bytes()


def resized_jpeg(data, scale=0.8, quality=70):
    img = Image.open(io.BytesIO(data)).convert("RGB")
    img = img.resize((int(img.width * scale), int(img.height * scale)))
    out = io.BytesIO()
    img.save(out, "JPEG", quality=quality)
    return out.getvalue()


def test_same_image_is_duplicate():
    h = phash_hex(photo("container_reusable.jpg"))
    assert len(h) == 16
    assert is_duplicate(h, [h])


def test_resized_and_reencoded_is_duplicate():
    a = phash_hex(photo("container_reusable.jpg"))
    b = phash_hex(resized_jpeg(photo("container_reusable.jpg")))
    assert is_duplicate(b, [a])


def test_different_photos_are_not_duplicates():
    a = phash_hex(photo("container_reusable.jpg"))
    b = phash_hex(photo("stop_sign_fcu.jpg"))
    assert not is_duplicate(b, [a])
    assert not is_duplicate(a, [])


def test_handler_returns_hash_and_flag():
    data = photo("tumbler.jpg")
    first = handle({"image_b64": base64.b64encode(data).decode(), "recent": []})
    assert first["duplicate"] is False
    again = handle({"image_b64": base64.b64encode(data).decode(),
                    "recent": [first["hash"]]})
    assert again == {"hash": first["hash"], "duplicate": True}
