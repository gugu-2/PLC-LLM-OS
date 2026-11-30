# scratch/test_assembly.py
import sys
import os

from build_biw_framing import get_var_block
from generate_phases import get_phase1_tmr
from generate_phase2 import get_phase2_observer
from generate_phase3 import get_phase3_mpc
from generate_phase4 import get_phase4_packml
from generate_phase5 import get_phase5_alarms
from generate_phase6 import get_phase6_safety
from generate_phase7 import get_phase7_telemetry

def assemble():
    p0 = get_var_block()
    p1 = get_phase1_tmr()
    p2 = get_phase2_observer()
    p3 = get_phase3_mpc()
    p4 = get_phase4_packml()
    p5 = get_phase5_alarms()
    p6 = get_phase6_safety()
    p7 = get_phase7_telemetry()

    full_st = "\n".join([p0, p1, p2, p3, p4, p5, p6, p7])
    print(f"Total ST character count: {len(full_st):,} chars")
    print(f"Part 0 (VAR):    {len(p0):,} chars")
    print(f"Part 1 (TMR):    {len(p1):,} chars")
    print(f"Part 2 (Obs):    {len(p2):,} chars")
    print(f"Part 3 (MPC):    {len(p3):,} chars")
    print(f"Part 4 (PackML): {len(p4):,} chars")
    print(f"Part 5 (Alarms): {len(p5):,} chars")
    print(f"Part 6 (Safety): {len(p6):,} chars")
    print(f"Part 7 (Telem):  {len(p7):,} chars")

    with open("scratch/test_out.st", "w", encoding="utf-8") as f:
        f.write(full_st)
    print("Wrote scratch/test_out.st")

if __name__ == "__main__":
    assemble()
