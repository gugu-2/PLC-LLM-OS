"""
Assembler for FB_Plastics_Thermoforming_3Station_RotaryMold
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

from p1_declarations import generate_p1
from p2_tmr_voting import generate_p2
from p3_state_space_ir64 import generate_p3
from p4_mpc_unrolled import generate_p4
from p5_packml_fsm import generate_p5
from p6_alarms_isa182 import generate_p6
from p7_safety_sif import generate_p7
from p8_telemetry_spc import generate_p8


def main():
    parts = [
        ("P1 Declarations", generate_p1()),
        ("P2 TMR Voting", generate_p2()),
        ("P3 State-Space & 64-Zone IR", generate_p3()),
        ("P4 Unrolled N=8 MPC", generate_p4()),
        ("P5 17-State PackML FSM", generate_p5()),
        ("P6 ISA-18.2 Alarms", generate_p6()),
        ("P7 Cat 4 PL e Safety", generate_p7()),
        ("P8 Telemetry & 50-Cycle SPC", generate_p8()),
    ]
    for name, txt in parts:
        print(f"  {name:30s}: {len(txt):8,d} chars, {len(txt.splitlines()):5d} lines")

    full_st = "\n".join(txt for _, txt in parts)
    out_st = Path(__file__).parent / "FB_Plastics_Thermoforming_3Station_RotaryMold.st"
    out_st.write_text(full_st, encoding="utf-8")
    print(f"\nAssembled {out_st}: {len(full_st):,d} chars, {len(full_st.splitlines()):,d} lines")


if __name__ == "__main__":
    main()
