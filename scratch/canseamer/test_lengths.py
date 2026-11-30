#!/usr/bin/env python3
import sys
import os

from canseamer_p1_vars import generate_header_and_vars
from canseamer_p1b_init import generate_cold_start_init
from canseamer_p2_tmr import generate_phase1_tmr
from canseamer_p3_observer import generate_phase2_observer
from canseamer_p4_mpc import generate_phase3_mpc
from canseamer_p5_fsm import generate_phase4_packml
from canseamer_p6_alarms import generate_phase5_alarms
from canseamer_p7_safety import generate_phase6_safety
from canseamer_p8_telemetry import generate_phase7_telemetry

def main():
    phases = [
        ("Header & VARs", generate_header_and_vars()),
        ("Cold Start Init", generate_cold_start_init()),
        ("Phase 1: TMR 2oo3", generate_phase1_tmr()),
        ("Phase 2: Observer", generate_phase2_observer()),
        ("Phase 3: MPC N=8", generate_phase3_mpc()),
        ("Phase 4: PackML FSM", generate_phase4_packml()),
        ("Phase 5: Alarms", generate_phase5_alarms()),
        ("Phase 6: Safety SIF", generate_phase6_safety()),
        ("Phase 7: Telemetry & SPC", generate_phase7_telemetry()),
    ]
    
    total_chars = 0
    total_lines = 0
    print("=" * 60)
    print("PHASE CHARACTER COUNT BREAKDOWN")
    print("=" * 60)
    for name, content in phases:
        c = len(content)
        l = len(content.splitlines())
        total_chars += c
        total_lines += l
        print(f"{name:<25} : {c:>8,} chars | {l:>6,} lines")
    print("=" * 60)
    print(f"{'TOTAL':<25} : {total_chars:>8,} chars | {total_lines:>6,} lines")
    print("=" * 60)

if __name__ == "__main__":
    main()
