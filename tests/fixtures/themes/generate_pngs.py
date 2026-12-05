#!/usr/bin/env python3
"""Rebuild/check the repository-owned flat-colour PNG pool (Python stdlib only).

Normal Lua tests consume pngs.bin directly; Python is an authoring/check tool,
not a suite prerequisite. No installed theme or production recognizer is read.
"""
import argparse
from pathlib import Path
import re
import struct
import zlib

HERE = Path(__file__).resolve().parent


def chunk(kind, body):
    return (struct.pack('>I', len(body)) + kind + body
            + struct.pack('>I', zlib.crc32(kind + body)))


def png(width, height):
    # Original, opaque neutral-grey pixels: no third-party artwork or guide art.
    scanlines = (b'\0' + bytes((51, 51, 51)) * width) * height
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(scanlines, 9)) + chunk(b'IEND', b''))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    sizes = sorted({(int(w), int(h)) for w, h in
                    re.findall(r'="(\d+)x(\d+)"', (HERE / 'data.lua').read_text())})
    assert sizes
    pool = bytearray()
    for width, height in sizes:
        image = png(width, height)
        # Explicit framing avoids depending on the production ZIP/PNG reader to
        # prepare the fixtures that test that reader.
        pool += struct.pack('>III', width, height, len(image)) + image
    target = HERE / 'pngs.bin'
    if args.check:
        assert target.read_bytes() == pool, 'PNG pool is stale; regenerate it'
    else:
        target.write_bytes(pool)
    print(f'{len(sizes)} valid RGB PNGs, {len(pool)} bytes: '
          + ('verified' if args.check else 'generated'))


if __name__ == '__main__':
    main()
