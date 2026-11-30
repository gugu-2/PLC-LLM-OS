"""Assembler script for FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer."""

import sys
import uuid
import json
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from common_helpers import check_st_balance
from part0_declarations import build_declarations
from part1_tmr_voting import build_init_and_phase1
from part2_state_space_rheology import build_phase2
from part3_mpc_and_multiloop_control import build_phase3
from part4_packml_fsm import build_phase4
from part5_isa18_alarms import build_phase5
from part6_safety_sif_and_telemetry import build_phase6_and_phase7


def main():
    p0 = build_declarations()
    p1 = build_init_and_phase1()
    p2 = build_phase2()
    p3 = build_phase3(pgd_iters=1)
    p4 = build_phase4()
    p5 = build_phase5()
    p6 = build_phase6_and_phase7()

    parts = [
        ("Part 0 (Declarations)", p0),
        ("Part 1 (Init + TMR 2oo3)", p1),
        ("Part 2 (State-Space + Rheology)", p2),
        ("Part 3 (N=8 MPC + Multi-Loop)", p3),
        ("Part 4 (17-State PackML FSM)", p4),
        ("Part 5 (ISA-18.2 Alarms)", p5),
        ("Part 6 (Cat 4 PL e SIF + Telemetry/SPC)", p6),
    ]

    for name, txt in parts:
        print(f"  {name:40s}: {len(txt):8,d} chars")

    full_st = "".join(t for _, t in parts)
    print(f"\nTotal ST characters: {len(full_st):,d}")
    bal = check_st_balance(full_st)
    print("Parity check:", bal)

    out_dir = Path(__file__).resolve().parent
    st_path = out_dir / "FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Wrote ST file: {st_path}")


if __name__ == "__main__":
    main()
