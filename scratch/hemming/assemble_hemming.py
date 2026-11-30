# scratch/hemming/assemble_hemming.py
"""
Assembles all 8 phases of FB_Automotive_BIW_RollerHemming_DoorClosure,
validates syntax & semantics, and reports detailed metrics.
"""

import sys, os
sys.path.insert(0, os.path.abspath("."))

from scratch.hemming.hemming_p1_vars import generate_p1
from scratch.hemming.hemming_p2_tmr import generate_p2
from scratch.hemming.hemming_p3_observer import generate_p3
from scratch.hemming.hemming_p4_mpc import generate_p4
from scratch.hemming.hemming_p5_fsm import generate_p5
from scratch.hemming.hemming_p6_alarms import generate_p6
from scratch.hemming.hemming_p7_safety import generate_p7
from scratch.hemming.hemming_p8_telemetry import generate_p8
from validate_iec import check_parity
from validate_semantic import validate_semantic_st

def assemble():
    phases = [
        ("Phase 1: Header & Variables", generate_p1()),
        ("Phase 2: 2oo3 TMR Voting", generate_p2()),
        ("Phase 3: Cyber-Physical Observer", generate_p3()),
        ("Phase 4: Receding-Horizon MPC", generate_p4()),
        ("Phase 5: PackML 17-State FSM", generate_p5()),
        ("Phase 6: ANSI/ISA-18.2 Alarms", generate_p6()),
        ("Phase 7: ISO 13849-1 Safety SIF", generate_p7()),
        ("Phase 8: Telemetry & SPC", generate_p8())
    ]

    print("Phase Character Counts:")
    for name, content in phases:
        print(f"  {name:35s}: {len(content):,} chars")

    full_st = "\n\n".join(p[1] for p in phases)
    total_chars = len(full_st)
    print(f"\nTotal Assembled Function Block: {total_chars:,} characters")

    st_path = "scratch/hemming/FB_Automotive_BIW_RollerHemming_DoorClosure.st"
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(full_st)
    print(f"Wrote raw ST to {st_path}")

    # Parity check
    parity_res = check_parity(full_st, min_chars=350000, max_chars=480000)
    print(f"\nParity Verdict: {parity_res['verdict']}")
    print(f"Errors: {parity_res['errors']}")
    print(f"Warnings: {parity_res['warnings']}")
    print(f"Counts: {parity_res['counts']}")

    # Semantic check
    sem_report = validate_semantic_st(full_st, filepath=st_path)
    print(f"\nSemantic Verdict: {sem_report.verdict}")
    print(f"Semantic Errors: {sem_report.errors}")
    print(f"Semantic Warnings: {sem_report.warnings}")
    print(f"Semantic Metrics: {sem_report.metrics}")

    if parity_res["verdict"] == "PASS" and sem_report.verdict in ("PASS", "WARN") and not sem_report.errors:
        print("\nALL STRUCTURAL, SYNTACTIC & SEMANTIC CHECKS PASSED!")
        return full_st
    else:
        print("\nVALIDATION FAILED!")
        return None

if __name__ == "__main__":
    assemble()
