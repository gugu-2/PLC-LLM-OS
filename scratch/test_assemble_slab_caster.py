# scratch/test_assemble_slab_caster.py
# -*- coding: utf-8 -*-
"""
Test Assembly and Character Count Checker for Heavy Slab Caster FB
"""

import sys
import os

from p1_header_var import get_header_and_var
from p2_phase1_tmr import get_phase1_tmr
from p3_phase2_state_space import get_phase2_state_space
from p4_phase3_mpc import get_phase3_mpc
from p5_phase4_fsm import get_phase4_fsm
from p6_phase5_alarms import get_phase5_alarms
from p7_phase6_safety import get_phase6_safety
from p8_phase7_telemetry import get_phase7_telemetry

def assemble_code():
    parts = [
        ("Part 1: Header & VAR", get_header_and_var()),
        ("Part 2: Phase 1 TMR", get_phase1_tmr()),
        ("Part 3: Phase 2 State-Space", get_phase2_state_space()),
        ("Part 4: Phase 3 MPC", get_phase3_mpc()),
        ("Part 5: Phase 4 FSM", get_phase4_fsm()),
        ("Part 6: Phase 5 Alarms", get_phase5_alarms()),
        ("Part 7: Phase 6 Safety", get_phase6_safety()),
        ("Part 8: Phase 7 Telemetry", get_phase7_telemetry()),
    ]
    
    total_chars = 0
    full_code = []
    print("=== BREAKDOWN BY MODULE ===")
    for name, content in parts:
        char_len = len(content)
        line_len = len(content.splitlines())
        total_chars += char_len
        print(f"{name:30} : {char_len:7,} chars | {line_len:5,} lines")
        full_code.append(content)
        
    full_str = "\n".join(full_code)
    print("===========================")
    print(f"TOTAL CODE CHARACTERS : {len(full_str):,}")
    print(f"TOTAL CODE LINES      : {len(full_str.splitlines()):,}")
    return full_str

if __name__ == "__main__":
    code = assemble_code()
