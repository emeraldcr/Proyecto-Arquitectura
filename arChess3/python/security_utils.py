"""Utilidades de seguridad básica para arChess 3.0."""

from __future__ import annotations

import hashlib
from itertools import cycle


def token_hash(token: str) -> str:
    """Retorna hash SHA-256 hexadecimal de un token simple de sesión."""
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


def xor_bytes(data: bytes, key: bytes) -> bytes:
    """Ofuscación XOR básica (no criptografía fuerte)."""
    if not key:
        raise ValueError("key no puede estar vacía")
    return bytes(b ^ k for b, k in zip(data, cycle(key)))


def xor_text(text: str, key: str) -> str:
    """Aplica XOR a texto UTF-8 y retorna hex string."""
    raw = xor_bytes(text.encode("utf-8"), key.encode("utf-8"))
    return raw.hex()


def xor_text_decode(hex_text: str, key: str) -> str:
    """Revierte XOR desde hex string."""
    raw = bytes.fromhex(hex_text)
    out = xor_bytes(raw, key.encode("utf-8"))
    return out.decode("utf-8", errors="strict")
