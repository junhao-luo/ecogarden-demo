"""Perceptual hashes for the duplicate-photo check. Photos are never stored."""
import io

import imagehash
from PIL import Image


def phash_hex(image_bytes: bytes) -> str:
    with Image.open(io.BytesIO(image_bytes)) as img:
        return str(imagehash.phash(img))


def is_duplicate(new_hex: str, recent_hex: list[str], max_distance=8) -> bool:
    new = imagehash.hex_to_hash(new_hex)
    return any(new - imagehash.hex_to_hash(h) <= max_distance for h in recent_hex)
