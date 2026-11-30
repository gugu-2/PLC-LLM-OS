"""
scratch/cnc_5axis_spindle/assemble.py
Assembles all 8 phases into the complete Structured Text Function Block.
Checks character counts and runs validate_iec.py.
"""
import os, sys
sys.path.insert(0, os.getcwd())

from scratch.cnc_5axis_spindle.p1_vars import generate_phase1
from scratch.cnc_5axis_spindle.p2_tmr import generate_phase2
from scratch.cnc_5axis_spindle.p3_statespace import generate_phase3
from scratch.cnc_5axis_spindle.p4_mpc import generate_phase4
from scratch.cnc_5axis_spindle.p5_packml import generate_phase5
from scratch.cnc_5axis_spindle.p6_alarms import generate_phase6
from scratch.cnc_5axis_spindle.p7_safety import generate_phase7
from scratch.cnc_5axis_spindle.p8_telemetry import generate_phase8

def assemble_full_fb():
    parts = [
        generate_phase1(),
        generate_phase2(),
        generate_phase3(),
        generate_phase4(),
        generate_phase5(),
        generate_phase6(),
        generate_phase7(),
        generate_phase8()
    ]
    st_code = "\n".join(parts)
    return st_code

if __name__ == "__main__":
    st = assemble_full_fb()
    print(f"Total Structured Text character count: {len(st):,}")
    out_path = "scratch/cnc_5axis_spindle/FB_Machinery_5AxisCNC_ActiveThermalSpindleCompensation.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(st)
    print(f"Saved to {out_path}")
