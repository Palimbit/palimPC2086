#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run the original keyboard program on pc2086_keyboard_8049 and check the
scan codes it sends.

Usage: python sim/keyboard/run.py --rom KEYBOARD.BIN [--out DIR]

The program image is the user's file and is only read. The bench presses
eight keys of the matrix one after another and decodes the serial frames on
the clock and data lines: one bit per falling clock edge, eight bits, most
significant first. The expected codes are the PC/XT set: the power-on
completion code AA, then make and break (make + 80h) for each key. Icarus
Verilog (iverilog, vvp) must be on PATH.
"""
import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
# matrix position (row * 8 + column, as pc2086_matrix_input places it) and
# the PC/XT make code of the key
KEYS = [(0, 0x01, "Esc"), (3, 0x02, "1"), (12, 0x10, "Q"), (13, 0x1E, "A"),
        (6, 0x2A, "left Shift"), (67, 0x1C, "Enter"), (47, 0x39, "Space"), (1, 0x3B, "F1")]
START_MS, STEP_MS, HOLD_MS = 40, 50, 30


def decode(lines):
    frames, bits, last, lc, t0 = [], [], None, 1, None
    for line in lines:
        f = line.split()
        if not f or f[0] != "edge":
            continue
        t, c, d = int(f[1]), int(f[2]), int(f[3])
        if lc == 1 and c == 0:
            if last is not None and t - last > 10000 and bits:
                frames.append((t0, bits))
                bits = []
            if not bits:
                t0 = t
            bits.append(d)
            last = t
        lc = c
    if bits:
        frames.append((t0, bits))
    return [(t / 48000, int("".join(map(str, b)), 2), len(b)) for t, b in frames]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", required=True)
    ap.add_argument("--out", default="build/keyboard")
    a = ap.parse_args()
    out = (ROOT / a.out)
    out.mkdir(parents=True, exist_ok=True)
    image = Path(a.rom).read_bytes()
    if len(image) != 2048:
        sys.exit("the keyboard program is 2048 bytes")
    (out / "program.hex").write_text("".join(f"{b:02x}\n" for b in image))
    sched = "".join(f"{pos} {START_MS + STEP_MS * i} {START_MS + STEP_MS * i + HOLD_MS}\n"
                    for i, (pos, _, _) in enumerate(KEYS))
    (out / "keys.txt").write_text(sched)
    vvp = out / "keyboard.vvp"
    subprocess.run(["iverilog", "-g2012", "-I", str(ROOT / "boards/sidi"), "-o", str(vvp),
                    str(ROOT / "sim/keyboard/pc2086_keyboard_tb.sv"),
                    str(ROOT / "rtl/pc2086_keyboard_8049.sv"),
                    str(ROOT / "vendor/palim8049/rtl/palim8049.sv")], check=True)
    ms = START_MS + STEP_MS * len(KEYS) + 20
    run = subprocess.run(["vvp", "-n", str(vvp), f"+rom={(out / 'program.hex').as_posix()}",
                          f"+ms={ms}", f"+keys={(out / 'keys.txt').as_posix()}"],
                         capture_output=True, text=True, check=True)
    (out / "lines.log").write_text(run.stdout)
    frames = decode(run.stdout.splitlines())
    want = [0xAA] + [c for _, m, _ in KEYS for c in (m, m | 0x80)]
    got = [code for _, code, n in frames]
    result = {
        "frames": [{"ms": round(t, 3), "code": f"{c:02X}", "bits": n} for t, c, n in frames],
        "expected": [f"{c:02X}" for c in want],
        "keys": [{"position": p, "make": f"{m:02X}", "key": k} for p, m, k in KEYS],
        "fault": "FAULT" in run.stdout,
        "passed": got == want and all(n == 8 for _, _, n in frames) and "FAULT" not in run.stdout,
    }
    (out / "result.json").write_text(json.dumps(result, indent=1) + "\n")
    print(json.dumps(result, indent=1))
    sys.exit(0 if result["passed"] else 1)


if __name__ == "__main__":
    main()
