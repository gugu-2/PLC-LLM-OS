"""
scratch/czochralski/assemble_cz.py
Assembles all 8 phases of FB_Semiconductor_Czochralski_12InchIngotPuller,
counts characters and lines, checks parity, and writes test file.
"""

import os
import sys

from cz_p1_vars import generate_phase1_vars
from cz_p2_tmr import generate_phase2_tmr
from cz_p3_observer import generate_phase3_observer
from cz_p4_mpc import generate_phase4_mpc
from cz_p5_fsm import generate_phase5_fsm
from cz_p6_alarms import generate_phase6_alarms
from cz_p7_safety import generate_phase7_safety
from cz_p8_telemetry import generate_phase8_telemetry

def assemble():
    parts = []
    print("Generating Phase 1 Variables...")
    parts.append(generate_phase1_vars())
    
    print("Generating Phase 2 TMR Voting...")
    parts.append(generate_phase2_tmr())
    
    print("Generating Phase 3 Observer...")
    parts.append(generate_phase3_observer())
    
    print("Generating Phase 4 MPC...")
    parts.append(generate_phase4_mpc())
    
    print("Generating Phase 5 FSM...")
    parts.append(generate_phase5_fsm())
    
    print("Generating Phase 6 Alarms...")
    parts.append(generate_phase6_alarms())
    
    print("Generating Phase 7 Safety...")
    parts.append(generate_phase7_safety())
    
    print("Generating Phase 8 Telemetry...")
    parts.append(generate_phase8_telemetry())
    
    full_code = "\n".join(parts)
    return full_code

if __name__ == "__main__":
    code = assemble()
    char_count = len(code)
    line_count = len(code.splitlines())
    print("=" * 60)
    print(f"Total Assembled Character Count: {char_count:,}")
    print(f"Total Assembled Line Count:      {line_count:,}")
    print("=" * 60)
    
    with open("scratch/czochralski/test_cz.st", "w", encoding="utf-8") as f:
        f.write(code)
    print("Saved test_cz.st")
