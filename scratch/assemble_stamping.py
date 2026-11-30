# scratch/assemble_stamping.py
"""
Assembly and Validation Script for FB_Automotive_Stamping_6000TonMultiStationServoTransferPress
"""

import sys
import os

sys.path.insert(0, os.path.abspath("scratch"))
sys.path.insert(0, os.path.abspath("."))

# Import modular builder sections
from build_transfer_press import generate_header_and_io
from builder_stamping import build_var_block
from st_phase0_init import generate_phase0
from st_phase1_tmr import generate_phase1
from st_phase2_observer import generate_phase2
from st_phase3_mpc import generate_phase3
from st_phase4_fsm import generate_phase4
from st_phase5_alarms import generate_phase5
from st_phase6_sif import generate_phase6
from st_phase7_telemetry import generate_phase7

import validate_iec

def assemble(num_mpc_iterations=2):
    sections = [
        generate_header_and_io(),
        build_var_block(),
        generate_phase0(),
        generate_phase1(),
        generate_phase2(),
        generate_phase3(num_iterations=num_mpc_iterations),
        generate_phase4(),
        generate_phase5(),
        generate_phase6(),
        generate_phase7()
    ]
    return "\n".join(sections)

def main():
    print("Assembling FB_Automotive_Stamping_6000TonMultiStationServoTransferPress...")
    code_2it = assemble(num_mpc_iterations=2)
    print(f"Total Characters (2 iters): {len(code_2it):,}")
    print(f"Total Lines (2 iters): {len(code_2it.splitlines()):,}")

    res = validate_iec.check_parity(code_2it, min_chars=100000, max_chars=700000)
    print("\nParity Check Verdict:", res["verdict"])
    print("Errors:", res["errors"])
    print("Warnings:", res["warnings"])
    print("Counts:", res["counts"])

if __name__ == "__main__":
    main()
