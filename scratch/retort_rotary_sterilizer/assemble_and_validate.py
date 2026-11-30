# scratch/retort_rotary_sterilizer/assemble_and_validate.py
"""
Assembles all phases for FB_FoodBev_Retort_RotarySterilizer_Overpressure,
saves the full Structured Text file, and performs rigorous validation.
Target character range: 350,000 to 480,000 characters.
"""

import sys
from pathlib import Path

# Add project root and local dir to sys.path
sys.path.insert(0, str(Path(".").resolve()))
sys.path.insert(0, str(Path(__file__).parent.resolve()))

import gen_p0_declarations
import gen_p1_tmr_voting
import gen_p2_statespace_observer
import gen_p3_mpc_controller
import gen_p4_packml_fsm
import gen_p5_isa18_alarms
import gen_p6_lethality_accumulator
import gen_p7_safety_telemetry
from validate_iec import check_parity, validate_iec_st

def assemble():
    phases = [
        ("Phase 0 (Declarations)", gen_p0_declarations.generate_phase0()),
        ("Phase 1 (TMR 2oo3 Voting)", gen_p1_tmr_voting.generate_phase1()),
        ("Phase 2 (State-Space Observer)", gen_p2_statespace_observer.generate_phase2()),
        ("Phase 3 (Receding Horizon MPC)", gen_p3_mpc_controller.generate_phase3()),
        ("Phase 4 (PackML FSM)", gen_p4_packml_fsm.generate_phase4()),
        ("Phase 5 (ISA-18.2 Alarms)", gen_p5_isa18_alarms.generate_phase5()),
        ("Phase 6 (Ball Lethality F0 32 Zones)", gen_p6_lethality_accumulator.generate_phase6()),
        ("Phase 7 & 8 (Safety & Telemetry)", gen_p7_safety_telemetry.generate_phase7_and_8()),
    ]

    total_chars = 0
    total_lines = 0
    print("=" * 80)
    print("PHASE BREAKDOWN FOR FB_FoodBev_Retort_RotarySterilizer_Overpressure")
    print("=" * 80)
    for name, code in phases:
        c_len = len(code)
        l_len = len(code.splitlines())
        total_chars += c_len
        total_lines += l_len
        print(f"{name:40s}: {c_len:8,d} chars | {l_len:6,d} lines")
    print("-" * 80)
    full_code = "\n".join(code for _, code in phases)
    print(f"{'TOTAL ASSEMBLED FUNCTION BLOCK':40s}: {len(full_code):8,d} chars | {len(full_code.splitlines()):6,d} lines")
    print("=" * 80)

    out_file = Path(__file__).parent / "FB_FoodBev_Retort_RotarySterilizer_Overpressure.st"
    out_file.write_text(full_code, encoding="utf-8")
    print(f"Wrote ST file to: {out_file.resolve()}")

    # Parity check
    parity_result = check_parity(full_code, min_chars=350000, max_chars=480000)
    print("\nPARITY VALIDATION RESULT:")
    print(f"Verdict : {parity_result['verdict']}")
    print(f"Counts  : {parity_result['counts']}")
    if parity_result["errors"]:
        print("\nERRORS:")
        for err in parity_result["errors"]:
            print(f"  - {err}")
    if parity_result["warnings"]:
        print("\nWARNINGS:")
        for w in parity_result["warnings"]:
            print(f"  - {w}")

    return full_code, parity_result

if __name__ == "__main__":
    assemble()
