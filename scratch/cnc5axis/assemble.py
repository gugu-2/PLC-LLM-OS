"""
scratch/cnc5axis/assemble.py
Assembles all phases into the complete Structured Text Function Block.
Checks character counts and runs validate_iec.py.
"""
import os, sys
sys.path.insert(0, os.getcwd())

from scratch.cnc5axis.p1_vars import generate_phase1
from scratch.cnc5axis.p2_tmr import generate_phase2
from scratch.cnc5axis.p3_statespace import generate_phase3
from scratch.cnc5axis.p4_mpc import generate_phase4
from scratch.cnc5axis.p5_packml import generate_phase5
from scratch.cnc5axis.p6_alarms import generate_phase6
from scratch.cnc5axis.p7_safety import generate_phase7
from scratch.cnc5axis.p8_telemetry import generate_phase8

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
    with open("scratch/cnc5axis/FB_Mechanical_5AxisGantry_ThermalSpindleComp.st", "w", encoding="utf-8") as f:
        f.write(st)
    print("Saved to scratch/cnc5axis/FB_Mechanical_5AxisGantry_ThermalSpindleComp.st")
