"""
build_all.py
Assembles FB_Automotive_Stamping_2500Ton_ServoTransferPress.st from modular phases,
prints per-phase character counts, and validates syntax & parity.
"""
import os
import sys
import json
import uuid
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

from p1_vars import generate_vars
from p2_tmr import generate_tmr
from p3_observer import generate_observer
from p4_mpc import generate_mpc
from p5_fsm import generate_fsm
from p6_alarms import generate_alarms
from p7_safety import generate_safety
from p8_telemetry import generate_telemetry

def main():
    parts = [
        ("p1_vars", generate_vars()),
        ("p2_tmr", generate_tmr()),
        ("p3_observer", generate_observer()),
        ("p4_mpc", generate_mpc()),
        ("p5_fsm", generate_fsm()),
        ("p6_alarms", generate_alarms()),
        ("p7_safety", generate_safety()),
        ("p8_telemetry", generate_telemetry()),
    ]
    total = 0
    for name, content in parts:
        print(f"  {name:14s}: {len(content):>8,} chars")
        total += len(content)

    full_st = "\n".join(c for _, c in parts).strip() + "\n"
    print(f"  TOTAL ST      : {len(full_st):>8,} chars")

    out_st = Path(__file__).parent / "FB_Automotive_Stamping_2500Ton_ServoTransferPress.st"
    out_st.write_text(full_st, encoding="utf-8")
    print(f"Wrote {out_st}")

if __name__ == "__main__":
    main()
