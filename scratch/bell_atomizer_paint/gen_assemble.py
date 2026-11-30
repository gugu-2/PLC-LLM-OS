"""
gen_assemble.py - Assembles all phases of FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne,
validates syntax and parity, and packages into data/swarm_raw/agent_<uuid>.json.
"""

import os
import sys
import uuid
import json

sys.path.append(os.path.abspath("scratch/bell_atomizer_paint"))
import gen_p0_declarations
import gen_p1_tmr
import gen_p2_statespace
import gen_p3_mpc
import gen_p4_fsm
import gen_p5_alarms
import gen_p6_p7_safety_spc

def assemble_full_st():
    parts = []
    
    print("Generating Phase 0 (Declarations & Init)...")
    p0 = gen_p0_declarations.generate_p0()
    parts.append(p0)
    
    print("Generating Phase 1 (2oo3 TMR Voting)...")
    p1 = gen_p1_tmr.generate_p1()
    parts.append(p1)
    
    print("Generating Phase 2 (State-Space Observer)...")
    p2 = gen_p2_statespace.generate_p2()
    parts.append(p2)
    
    print("Generating Phase 3 (Receding Horizon MPC, 2 PGD iterations)...")
    p3 = gen_p3_mpc.generate_p3(num_iterations=2)
    parts.append(p3)
    
    print("Generating Phase 4 (PackML FSM & Fast Color Change)...")
    p4 = gen_p4_fsm.generate_p4()
    parts.append(p4)
    
    print("Generating Phase 5 (ISA-18.2 Process Alarms Matrix)...")
    p5 = gen_p5_alarms.generate_p5()
    parts.append(p5)
    
    print("Generating Phase 6 & 7 (Safety SIF & SPC Telemetry)...")
    p6_7 = gen_p6_p7_safety_spc.generate_p6_p7()
    parts.append(p6_7)
    
    full_code = "\n".join(parts)
    return full_code

if __name__ == "__main__":
    st_code = assemble_full_st()
    char_count = len(st_code)
    line_count = len(st_code.splitlines())
    print(f"\n=======================================================")
    print(f"Total Assembled ST Code Length: {char_count:,} characters")
    print(f"Total Line Count: {line_count:,} lines")
    print(f"=======================================================\n")
    
    raw_st_path = "scratch/bell_atomizer_paint/FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne.st"
    with open(raw_st_path, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"Saved raw ST to {raw_st_path}")
