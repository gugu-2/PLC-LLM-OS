# scratch/prismatic_electrolyte_fill/assemble_and_validate.py
# -*- coding: utf-8 -*-
import sys
import os
import subprocess

# Add scratch path
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

import part1_header_and_declarations
import part2_tmr_sensor_voting
import part3_statespace_estimation
import part4_mpc_optimization
import part5_packml_fsm
import part6_alarms_and_diagnostics
import part7_telemetry_spc_marshalling

def build_complete_code():
    p1 = part1_header_and_declarations.get_part1()
    p2 = part2_tmr_sensor_voting.get_part2()
    p3 = part3_statespace_estimation.get_part3()
    p4 = part4_mpc_optimization.get_part4()
    p5 = part5_packml_fsm.get_part5()
    p6 = part6_alarms_and_diagnostics.get_part6()
    p7 = part7_telemetry_spc_marshalling.get_part7()

    full_code = "\n".join([p1, p2, p3, p4, p5, p6, p7])
    return full_code

if __name__ == '__main__':
    st_text = build_complete_code()
    print(f"Total Character Count: {len(st_text)}")
    print(f"Total Line Count: {len(st_text.splitlines())}")

    # Write to a temporary .st file for validation
    temp_st_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "temp_ev_battery.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(st_text)

    print(f"Saved temporary ST file to: {temp_st_path}")

    # Run validate_iec.py
    root_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
    validator_path = os.path.join(root_dir, "validate_iec.py")
    cmd = ["python", validator_path, temp_st_path, "--min-chars", "350000", "--max-chars", "480000"]
    print(f"Executing validation: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("STDOUT:\n", res.stdout)
    if res.stderr:
        print("STDERR:\n", res.stderr)
    print("Return code:", res.returncode)
