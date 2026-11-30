"""
build_and_test.py — Assemble FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding
from modular phases and check character count before full validation & packaging.
"""

import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

from p1_vars import generate_p1_vars
from p2_tmr import generate_p2_tmr
from p3_observer import generate_p3_observer
from p4_mpc import generate_p4_mpc
from p5_packml_fsm import generate_p5_packml_fsm
from p6_alarms import generate_p6_alarms
from p7_safety import generate_p7_safety
from p8_telemetry_spc import generate_p8_telemetry_spc

def main():
    parts = [
        ("P1_Vars_Init",    generate_p1_vars()),
        ("P2_TMR_Voting",   generate_p2_tmr()),
        ("P3_Observer_SS",  generate_p3_observer()),
        ("P4_MPC_N8_PGD",   generate_p4_mpc()),
        ("P5_PackML_FSM",   generate_p5_packml_fsm()),
        ("P6_ISA182_Alarm", generate_p6_alarms()),
        ("P7_Safety_PLe",   generate_p7_safety()),
        ("P8_Telem_SPC",    generate_p8_telemetry_spc()),
    ]
    for name, txt in parts:
        print(f"  {name:18s}: {len(txt):>8,} chars")

    full_st = "\n".join(txt for _, txt in parts)
    print(f"  TOTAL             : {len(full_st):>8,} chars")

    out_st = Path("scratch/hairpin_stator/FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding.st")
    out_st.write_text(full_st, encoding="utf-8")
    print(f"Wrote {out_st}")

if __name__ == "__main__":
    main()
