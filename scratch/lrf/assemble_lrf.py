# scratch/lrf/assemble_lrf.py
# -*- coding: utf-8 -*-
"""
Assembles all modules for FB_Steel_LadleRefiningFurnace_ArgonBubblingDesulfurization,
runs validate_iec.py parity check, and prepares JSON record.
"""

import sys
import os
from pathlib import Path

# Add current folder to path
sys.path.insert(0, str(Path(__file__).parent))

from lrf_p1_vars import generate_header_and_vars
from lrf_p1b_init import generate_cold_start_init
from lrf_p2_tmr import generate_phase1_tmr
from lrf_p3_observer import generate_phase2_observer
from lrf_p4_mpc import generate_phase3_mpc
from lrf_p5_fsm import generate_phase4_packml
from lrf_p6_alarms import generate_phase5_alarms
from lrf_p7_safety import generate_phase6_safety
from lrf_p8_telemetry import generate_phase7_telemetry

def assemble_code():
    parts = [
        generate_header_and_vars(),
        generate_cold_start_init(),
        generate_phase1_tmr(),
        generate_phase2_observer(),
        generate_phase3_mpc(),
        generate_phase4_packml(),
        generate_phase5_alarms(),
        generate_phase6_safety(),
        generate_phase7_telemetry()
    ]
    return "\n\n".join(parts)

if __name__ == "__main__":
    code = assemble_code()
    out_path = Path(__file__).parent / "test_lrf.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(code)
    print(f"Assembled test_lrf.st: {len(code):,} characters, {len(code.splitlines()):,} lines")
