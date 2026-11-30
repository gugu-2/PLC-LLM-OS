"""gen_assemble.py: Assembles all modules for FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer,
checks IEC parity, character count bounds (350k - 480k), and writes the .st file.
"""

import sys
from pathlib import Path

# Add workspace root and scratch folder to sys.path
SCRIPT_DIR = Path(__file__).resolve().parent
ROOT_DIR = SCRIPT_DIR.parents[1]
sys.path.insert(0, str(ROOT_DIR))
sys.path.insert(0, str(SCRIPT_DIR))

from common_helpers import check_st_balance
from validate_iec import check_parity
import gen_p0_declarations
import gen_p1_tmr
import gen_p2_statespace
import gen_p3_mpc
import gen_p4_fsm
import gen_p5_alarms
import gen_p6_safety_telemetry


def main():
    print("=" * 70)
    print("Synthesizing FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer...")
    print("=" * 70)

    p0 = gen_p0_declarations.build_declarations()
    p1 = gen_p1_tmr.build_init_and_phase1()
    p2 = gen_p2_statespace.build_phase2()
    p3 = gen_p3_mpc.build_phase3(pgd_iters=1)
    p4 = gen_p4_fsm.build_phase4()
    p5 = gen_p5_alarms.build_phase5()
    p6 = gen_p6_safety_telemetry.build_phase6_and_phase7()

    parts = [
        ("Part 0 (Declarations)", p0),
        ("Part 1 (Init + 6-Triad TMR 2oo3)", p1),
        ("Part 2 (State-Space + Rheology)", p2),
        ("Part 3 (N=8 MPC + Multi-Loop)", p3),
        ("Part 4 (17-State PackML FSM)", p4),
        ("Part 5 (ISA-18.2 32-Ch Alarms)", p5),
        ("Part 6 (Cat 4 PL e SIF + Telemetry/SPC)", p6),
    ]

    for name, txt in parts:
        print(f"  {name:42s}: {len(txt):8,d} chars")

    full_st = "".join(t for _, t in parts)
    st_len = len(full_st)
    print("-" * 70)
    print(f"Total Structured Text character count: {st_len:,d} chars")
    print(f"Estimated token count: ~{st_len // 4:,d} tokens")
    print("-" * 70)

    # Parity check via helper
    bal = check_st_balance(full_st)
    print("Internal Parity Balance:", bal)

    # Parity check via validate_iec.py
    parity_res = check_parity(full_st, min_chars=350_000, max_chars=480_000)
    print(f"validate_iec Parity Verdict: {parity_res['verdict']}")
    print(f"Errors   : {parity_res['errors']}")
    print(f"Warnings : {parity_res['warnings']}")
    print(f"Counts   : {parity_res['counts']}")

    if parity_res['verdict'] != 'PASS':
        print("FAIL: Parity checks failed!")
        sys.exit(1)

    out_st_path = SCRIPT_DIR / "FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer.st"
    out_st_path.write_text(full_st, encoding="utf-8")
    print(f"Successfully wrote ST file to: {out_st_path}")
    print("=" * 70)


if __name__ == "__main__":
    main()
