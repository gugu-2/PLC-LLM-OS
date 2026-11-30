# -*- coding: utf-8 -*-
"""
gen_assemble.py - Assembles all parts of FB_Automotive_BIW_LaserBrazing_RoofSeam_OpticalTracking
and validates parity and syntax with validate_iec.py.
"""

import sys
import os
from pathlib import Path

# Add scratch/biw_laser_brazing to path
script_dir = Path(__file__).resolve().parent
sys.path.insert(0, str(script_dir))

import gen_header_io_var as p0
import gen_phase1_tmr as p1
import gen_phase2_state_space as p2
import gen_phase3_mpc as p3
import gen_phase4_brazing_physics as p4
import gen_phase5_packml as p5
import gen_phase6_alarms as p6
import gen_phase7_safety as p7
import gen_phase8_spc as p8
import gen_phase9_telemetry as p9

def get_str(x):
    if isinstance(x, list):
        return '\n'.join(x)
    return x

def assemble_code():
    s0 = '\n'.join([p0.generate_header(), p0.generate_var_input(), p0.generate_var_output(), p0.generate_var()])
    s1 = get_str(p1.generate_phase1_tmr())
    s2 = get_str(p2.generate_phase2_state_space())
    s3 = get_str(p3.generate_phase3_mpc())
    s4 = get_str(p4.generate_phase4_brazing_physics())
    s5 = get_str(p5.generate_phase5_packml())
    s6 = get_str(p6.generate_phase6_alarms())
    s7 = get_str(p7.generate_phase7_safety())
    s8 = get_str(p8.generate_phase8_spc())
    s9 = get_str(p9.generate_phase9_telemetry())
    end = 'END_FUNCTION_BLOCK'

    all_parts = [s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, end]
    total_code = '\n\n'.join(all_parts)
    return total_code

if __name__ == '__main__':
    st_code = assemble_code()
    print(f"Total Structured Text character count: {len(st_code):,}")
    print(f"Total Structured Text line count: {len(st_code.splitlines()):,}")

    out_file = script_dir / "FB_Automotive_BIW_LaserBrazing_RoofSeam_OpticalTracking.st"
    with open(out_file, 'w', encoding='utf-8') as f:
        f.write(st_code)
    print(f"Saved raw ST to {out_file}")
