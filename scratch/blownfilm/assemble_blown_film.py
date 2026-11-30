# -*- coding: utf-8 -*-
"""
Assembler Script for FB_Plastics_BlownFilm_DualLipAirRingGauge
"""

import os
import sys

# Add scratch/blownfilm to sys.path
dir_path = os.path.dirname(os.path.abspath(__file__))
if dir_path not in sys.path:
    sys.path.insert(0, dir_path)

import blownfilm_p1_vars
import blownfilm_p2_tmr
import blownfilm_p3_observer
import blownfilm_p4_mpc
import blownfilm_p5_fsm
import blownfilm_p6_alarms
import blownfilm_p7_safety
import blownfilm_p8_telemetry

def assemble():
    p1 = blownfilm_p1_vars.generate_p1_vars()
    p2 = blownfilm_p2_tmr.generate_p2_tmr()
    p3 = blownfilm_p3_observer.generate_p3_observer()
    p4 = blownfilm_p4_mpc.generate_p4_mpc()
    p5 = blownfilm_p5_fsm.generate_p5_fsm()
    p6 = blownfilm_p6_alarms.generate_p6_alarms()
    p7 = blownfilm_p7_safety.generate_p7_safety()
    p8 = blownfilm_p8_telemetry.generate_p8_telemetry()
    
    print(f"P1: {len(p1):,} chars")
    print(f"P2: {len(p2):,} chars")
    print(f"P3: {len(p3):,} chars")
    print(f"P4: {len(p4):,} chars")
    print(f"P5: {len(p5):,} chars")
    print(f"P6: {len(p6):,} chars")
    print(f"P7: {len(p7):,} chars")
    print(f"P8: {len(p8):,} chars")
    
    full_st = "\n\n".join([p1, p2, p3, p4, p5, p6, p7, p8])
    print(f"TOTAL ASSEMBLED: {len(full_st):,} chars")
    return full_st

if __name__ == "__main__":
    st = assemble()
    with open(os.path.join(dir_path, "FB_Plastics_BlownFilm_DualLipAirRingGauge.st"), "w", encoding="utf-8") as f:
        f.write(st)
    print("Saved ST file.")
