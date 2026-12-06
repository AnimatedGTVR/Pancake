#!/usr/bin/env python3
"""Convert the binary PPM produced by QEMU's screendump to a PNG."""

from __future__ import annotations

import struct
import sys
import zlib
from pathlib import Path


def read_token(stream) -> bytes:
    while True:
        char = stream.read(1)
        if not char:
            raise ValueError("unexpected end of PPM header")
        if char == b"#":
            stream.readline()
            continue
        if not char.isspace():
            break

    token = bytearray(char)
    while True:
        char = stream.read(1)
        if not char or char.isspace():
            return bytes(token)
        token.extend(char)


def chunk(kind: bytes, payload: bytes) -> bytes:
    return (
        struct.pack(">I", len(payload))
        + kind
        + payload
        + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)
    )


def convert(source: Path, destination: Path) -> None:
    with source.open("rb") as ppm:
        if read_token(ppm) != b"P6":
            raise ValueError("only binary P6 PPM files are supported")
        width = int(read_token(ppm))
        height = int(read_token(ppm))
        maximum = int(read_token(ppm))
        if maximum != 255:
            raise ValueError(f"unsupported PPM channel maximum: {maximum}")
        pixels = ppm.read()

    expected = width * height * 3
    if len(pixels) != expected:
        raise ValueError(f"expected {expected} RGB bytes, found {len(pixels)}")

    rows = b"".join(
        b"\x00" + pixels[offset : offset + width * 3]
        for offset in range(0, expected, width * 3)
    )
    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(rows, level=9))
        + chunk(b"IEND", b"")
    )
    destination.write_bytes(png)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(f"usage: {Path(sys.argv[0]).name} SOURCE.ppm DESTINATION.png")
    convert(Path(sys.argv[1]), Path(sys.argv[2]))
