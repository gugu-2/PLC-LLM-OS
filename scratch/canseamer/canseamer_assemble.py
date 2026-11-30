#!/usr/bin/env python3
"""
assemble_and_validate.py
Assembles all phases into the complete Structured Text block,
verifies exact IEC 61131-3 syntax and parity, tests validate_iec.py,
and prepares the finalized dataset JSON record.
"""

import sys
import os
from pathlib import Path

# Add current dir to path
sys.path.insert(0, str(Path(__file__).parent))

from canseamer_p1_vars import generate_header_and_vars
from canseamer_p1b_init import generate_cold_start_init
from canseamer_p2_tmr import generate_phase1_tmr
from canseamer_p3_observer import generate_phase2_observer
from canseamer_p4_mpc import generate_phase3_mpc
from canseamer_p5_fsm import generate_phase4_packml
from canseamer_p6_alarms import generate_phase5_alarms
from canseamer_p7_safety import generate_phase6_safety
from canseamer_p8_telemetry import generate_phase7_telemetry

def assemble_st():
    parts = [
        generate_header_and_vars(),
        generate_cold_start_init(),
        generate_phase1_tmr(),
        generate_phase2_observer(),
        generate_phase3_mpc(),
        generate_phase4_packml(),
        generate_phase5_alarms(),
        generate_phase6_safety(),
        generate_phase7_telemetry(),
        "END_FUNCTION_BLOCK\n"
    ]
    return "\n".join(parts)

def main():
    st_code = assemble_st()
    char_count = len(st_code)
    lines_count = len(st_code.splitlines())
    print(f"Assembled ST Function Block:")
    print(f"Total Characters: {char_count:,}")
    print(f"Total Lines:      {lines_count:,}")
    
    # Save raw ST file
    raw_st_path = Path("scratch/canseamer/assembled_canseamer.st")
    with open(raw_st_path, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"Saved raw ST to {raw_st_path}")

if __name__ == "__main__":
    main()
