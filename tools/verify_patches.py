#!/usr/bin/env python3
"""Verify the IPS patches in this repository against original ROMs.

The script is intentionally dependency-free. It reads each original ROM,
checks its size/CRC32/SHA-256, applies the IPS patch in memory, and checks the
patched SHA-256. It never writes a ROM to disk.

Usage:
    python tools/verify_patches.py --roms /path/to/original/roms
"""

from __future__ import annotations

import argparse
import hashlib
import sys
import zlib
from pathlib import Path

MODS = [
    {
        "name": "Micro Machines (Europe) - Smooth Angle",
        "patch": "micro-machines-1993-smooth-angle.ips",
        "rom": "Micro Machines (Europe).md",
        "size": 524288,
        "crc32": "7FFBD1AD",
        "sha256": "94175221fec37f1901d14dbcb821e8aa5d4bf22257994dfb2cc284f8974b00b3",
        "patched_sha256": "b449d1be9884eaa9eaed8ebe59518b268e56608accd644ad78e799dd9074cdbb",
    },
    {
        "name": "Micro Machines (Europe) - Smooth Angle 2P",
        "patch": "micro-machines-1993-smooth-angle-2p.ips",
        "rom": "Micro Machines (Europe).md",
        "size": 524288,
        "crc32": "7FFBD1AD",
        "sha256": "94175221fec37f1901d14dbcb821e8aa5d4bf22257994dfb2cc284f8974b00b3",
        "patched_sha256": "f485021910e8901297d68ccab74281a4e083eaf57116c7906fbc577dbd2984fd",
    },
    {
        "name": "Micro Machines - Military (Europe) (J-Cart) - Smooth Angle",
        "patch": "micro-machines-military-smooth-angle.ips",
        "rom": "Micro Machines - Military (Europe) (J-Cart).md",
        "size": 1048576,
        "crc32": "B3ABB15E",
        "sha256": "43e68f99620bb3dd0ff3b28d232ae43c5b6489716c4cde09725ab4b71704937e",
        "patched_sha256": "19df465afa8cee7a33e587c1d6ae7339f47a7e4b9aa2433be88081132f9d50fb",
    },
    {
        "name": "Micro Machines - Military (Europe) (J-Cart) - Smooth Angle 2P",
        "patch": "micro-machines-military-smooth-angle-2p.ips",
        "rom": "Micro Machines - Military (Europe) (J-Cart).md",
        "size": 1048576,
        "crc32": "B3ABB15E",
        "sha256": "43e68f99620bb3dd0ff3b28d232ae43c5b6489716c4cde09725ab4b71704937e",
        "patched_sha256": "356b5aca9d0cbc9c38ac8aae2af23bd21204e86ebf256be72c0a57c284409896",
    },
    {
        "name": "Micro Machines - Military (Europe) (J-Cart) - Smooth Angle + Smooth Shots",
        "patch": "micro-machines-military-smooth-angle-smooth-shots.ips",
        "rom": "Micro Machines - Military (Europe) (J-Cart).md",
        "size": 1048576,
        "crc32": "B3ABB15E",
        "sha256": "43e68f99620bb3dd0ff3b28d232ae43c5b6489716c4cde09725ab4b71704937e",
        "patched_sha256": "2072728981f6132d29ecaf4da280533a086bd3a6217feab8a24b96354f4087b5",
    },
    {
        "name": "Micro Machines - Military (Europe) (J-Cart) - Smooth Angle + Smooth Shots 2P",
        "patch": "micro-machines-military-smooth-angle-smooth-shots-2p.ips",
        "rom": "Micro Machines - Military (Europe) (J-Cart).md",
        "size": 1048576,
        "crc32": "B3ABB15E",
        "sha256": "43e68f99620bb3dd0ff3b28d232ae43c5b6489716c4cde09725ab4b71704937e",
        "patched_sha256": "651d5108622052b5cdb9941237198ef1b91d23d579cec2bc5e85818dc25b6944",
    },
    {
        "name": "Micro Machines - Turbo Tournament 96 (Europe) (Rev 1) (J-Cart) - Smooth Angle",
        "patch": "micro-machines-tt96-rev1-smooth-angle.ips",
        "rom": "Micro Machines - Turbo Tournament 96 (Europe) (Rev 1) (J-Cart).md",
        "size": 1048576,
        "crc32": "23319D0D",
        "sha256": "77ff023aa9f88aeb1605d3060b1331b816752b12b64ff2fe95d4a9f3c5dff946",
        "patched_sha256": "72adc1146fedc74bbfb337aa6a738732780d35e10993ca955ab7795cc1f82b80",
    },
    {
        "name": "Micro Machines - Turbo Tournament 96 (Europe) (Rev 1) (J-Cart) - Smooth Angle 2P",
        "patch": "micro-machines-tt96-rev1-smooth-angle-2p.ips",
        "rom": "Micro Machines - Turbo Tournament 96 (Europe) (Rev 1) (J-Cart).md",
        "size": 1048576,
        "crc32": "23319D0D",
        "sha256": "77ff023aa9f88aeb1605d3060b1331b816752b12b64ff2fe95d4a9f3c5dff946",
        "patched_sha256": "6dc5a763347bfddcc125331dd0b6298bafa2169355dd3ba4723053842aecb0b4",
    },
    {
        "name": "Micro Machines 2 - Turbo Tournament (Europe) (J-Cart) - Smooth Angle",
        "patch": "micro-machines-2-jcart-smooth-angle.ips",
        "rom": "Micro Machines 2 - Turbo Tournament (Europe) (J-Cart).md",
        "size": 1048576,
        "crc32": "42BFB7EB",
        "sha256": "57fa3662f589929d180648090104f8c802894602a6f660755121cb44918f382c",
        "patched_sha256": "bb06645bbc927c9969a6edd01974a29dc266a6249499b78c393087d0cea81bd9",
    },
    {
        "name": "Micro Machines 2 - Turbo Tournament (Europe) (J-Cart) - Smooth Angle 2P",
        "patch": "micro-machines-2-jcart-smooth-angle-2p.ips",
        "rom": "Micro Machines 2 - Turbo Tournament (Europe) (J-Cart).md",
        "size": 1048576,
        "crc32": "42BFB7EB",
        "sha256": "57fa3662f589929d180648090104f8c802894602a6f660755121cb44918f382c",
        "patched_sha256": "c442e8a6027b76a7c0def1a7fd6ad0832a8233e259a05bcc3bc102bc60ffa6ec",
    },
]


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def apply_ips(original: bytes, ips: bytes) -> bytes:
    """Apply an IPS patch, padding the output when a record is past EOF."""
    if ips[:5] != b"PATCH":
        raise ValueError("not an IPS file (missing PATCH header)")

    out = bytearray(original)
    pos = 5
    while pos < len(ips):
        if ips[pos:pos + 3] == b"EOF":
            break
        offset = int.from_bytes(ips[pos:pos + 3], "big")
        size = int.from_bytes(ips[pos + 3:pos + 5], "big")
        pos += 5
        if offset > len(out):
            out.extend(b"\x00" * (offset - len(out)))
        if size == 0:
            run_length = int.from_bytes(ips[pos:pos + 2], "big")
            value = ips[pos + 2]
            pos += 3
            out[offset:offset + run_length] = bytes([value]) * run_length
        else:
            out[offset:offset + size] = ips[pos:pos + size]
            pos += size
    return bytes(out)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--roms",
        type=Path,
        default=Path("roms"),
        help="directory containing the original ROM files (default: ./roms)",
    )
    parser.add_argument(
        "--patches",
        type=Path,
        default=Path(__file__).resolve().parent.parent / "patches",
        help="directory containing the .ips files (default: ../patches)",
    )
    args = parser.parse_args()

    failures = 0
    for mod in MODS:
        rom_path = args.roms / mod["rom"]
        patch_path = args.patches / mod["patch"]
        print(f"\n{mod['name']}")
        print(f"  ROM:   {rom_path}")
        print(f"  Patch: {patch_path}")

        if not rom_path.is_file():
            print("  FAIL: original ROM not found")
            failures += 1
            continue
        if not patch_path.is_file():
            print("  FAIL: patch not found")
            failures += 1
            continue

        original = rom_path.read_bytes()
        if len(original) != mod["size"]:
            print(f"  FAIL: size {len(original)} != {mod['size']}")
            failures += 1
            continue
        actual_crc = f"{zlib.crc32(original) & 0xFFFFFFFF:08X}"
        if actual_crc != mod["crc32"]:
            print(f"  FAIL: CRC32 {actual_crc} != {mod['crc32']}")
            failures += 1
            continue
        actual_sha = sha256(original)
        if actual_sha != mod["sha256"]:
            print(f"  FAIL: SHA-256 {actual_sha} != {mod['sha256']}")
            failures += 1
            continue

        patched = apply_ips(original, patch_path.read_bytes())
        patched_sha = sha256(patched)
        if patched_sha != mod["patched_sha256"]:
            print(f"  FAIL: patched SHA-256 {patched_sha} != {mod['patched_sha256']}")
            failures += 1
            continue

        print(f"  OK: CRC32 {actual_crc}, patched SHA-256 {patched_sha}")

    print()
    if failures:
        print(f"{failures} check(s) failed.")
        return 1
    print("All patches verified.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
