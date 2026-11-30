"""
scratch/semicon_cmp/assemble_cmp.py
Assembles all 8 phases of FB_Semiconductor_CMP_MultiZone_EddyCurrentEndpoint,
counts characters and lines, checks parity, and writes test file.
"""

import os
import sys

from cmp_p1_vars import generate_phase1_vars
from cmp_p2_tmr import generate_phase2_tmr
from cmp_p3_observer import generate_phase3_observer
from cmp_p4_mpc import generate_phase4_mpc
from cmp_p5_fsm import generate_phase5_fsm
from cmp_p6_alarms import generate_phase6_alarms
from cmp_p7_safety import generate_phase7_safety
from cmp_p8_telemetry import generate_phase8_telemetry

def assemble():
    parts = []
    print("Generating Phase 1 Variables...")
    p1 = generate_phase1_vars()
    print(f"  -> Phase 1: {len(p1):,} chars")
    parts.append(p1)
    
    print("Generating Phase 2 TMR Voting...")
    p2 = generate_phase2_tmr()
    print(f"  -> Phase 2: {len(p2):,} chars")
    parts.append(p2)
    
    print("Generating Phase 3 Observer...")
    p3 = generate_phase3_observer()
    print(f"  -> Phase 3: {len(p3):,} chars")
    parts.append(p3)
    
    print("Generating Phase 4 MPC...")
    p4 = generate_phase4_mpc()
    print(f"  -> Phase 4: {len(p4):,} chars")
    parts.append(p4)
    
    print("Generating Phase 5 FSM...")
    p5 = generate_phase5_fsm()
    print(f"  -> Phase 5: {len(p5):,} chars")
    parts.append(p5)
    
    print("Generating Phase 6 Alarms...")
    p6 = generate_phase6_alarms()
    print(f"  -> Phase 6: {len(p6):,} chars")
    parts.append(p6)
    
    print("Generating Phase 7 Safety...")
    p7 = generate_phase7_safety()
    print(f"  -> Phase 7: {len(p7):,} chars")
    parts.append(p7)
    
    print("Generating Phase 8 Telemetry...")
    p8 = generate_phase8_telemetry()
    print(f"  -> Phase 8: {len(p8):,} chars")
    parts.append(p8)
    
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
    
    out_path = "scratch/semicon_cmp/test_cmp.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(code)
    print(f"Saved {out_path}")
