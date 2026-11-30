"""Assemble FB_Electronics_FlipChip_ThermalCompressionBonder and check character count."""

import os
import sys
import json
import uuid
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from part0_decl import generate_part0
from part1_tmr import generate_part1
from part2_statespace import generate_part2
from part3_mpc import generate_part3
from part4_packml_fsm import generate_part4
from part5_alarms_spc import generate_part5
from part6_safety_telemetry import generate_part6

def main():
    p0 = generate_part0()
    p1 = generate_part1()
    p2 = generate_part2()
    p3 = generate_part3()
    p4 = generate_part4()
    p5 = generate_part5()
    p6 = generate_part6()

    parts = [
        ("Part 0 (Declarations)", p0),
        ("Part 1 (2oo3 TMR)", p1),
        ("Part 2 (8x8 State-Space)", p2),
        ("Part 3 (N=8 MPC PGD)", p3),
        ("Part 4 (17-State PackML)", p4),
        ("Part 5 (ISA-18.2 + SPC)", p5),
        ("Part 6 (SIF PL e + Telemetry)", p6),
    ]

    for name, txt in parts:
        print(f"{name:30s}: {len(txt):8,d} chars")

    full_code = "\n".join(txt for _, txt in parts)
    print(f"{'TOTAL ST CODE':30s}: {len(full_code):8,d} chars")

    out_dir = Path(os.path.dirname(os.path.abspath(__file__)))
    st_path = out_dir / "FB_Electronics_FlipChip_ThermalCompressionBonder.st"
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(full_code)
    print(f"Wrote raw ST to: {st_path}")

if __name__ == "__main__":
    main()
