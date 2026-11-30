"""
assemble.py — Assembles all 8 modular phases into FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner.st
and checks section character counts.
"""
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

from p1_vars import generate_p1_vars
from p2_tmr import generate_p2_tmr
from p3_observer import generate_p3_observer
from p4_mpc import generate_p4_mpc
from p5_fsm import generate_p5_fsm
from p6_alarms import generate_p6_alarms
from p7_safety import generate_p7_safety
from p8_telemetry import generate_p8_telemetry

def main():
    parts = [
        ("p1_vars", generate_p1_vars()),
        ("p2_tmr", generate_p2_tmr()),
        ("p3_observer", generate_p3_observer()),
        ("p4_mpc", generate_p4_mpc()),
        ("p5_fsm", generate_p5_fsm()),
        ("p6_alarms", generate_p6_alarms()),
        ("p7_safety", generate_p7_safety()),
        ("p8_telemetry", generate_p8_telemetry()),
    ]
    total = 0
    for name, text in parts:
        print(f"  {name:15s}: {len(text):8,d} chars")
        total += len(text)

    full_st = "\n".join(text for _, text in parts)
    out_path = Path(__file__).parent / "FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner.st"
    out_path.write_text(full_st, encoding="utf-8")
    print(f"Assembled {out_path} -> {len(full_st):,d} chars, {len(full_st.splitlines()):,d} lines")

if __name__ == "__main__":
    main()
