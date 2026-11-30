# scratch/build_retort_autoclave.py
"""
Assembly and Validation Script for Retort Autoclave Sterilization Line Function Block
Generates FB_FoodBev_Retort_ContinuousHydrostaticOverpressure_Fo
Validates with validate_iec.py
Saves to data/swarm_raw/agent_<uuid>.json
"""

import sys
import os
import json
import uuid
import subprocess

from retort_p1_vars import generate_vars
from retort_p2_tmr import generate_tmr
from retort_p3_observer import generate_observer
from retort_p4_mpc import generate_mpc
from retort_p5_fsm import generate_fsm
from retort_p6_alarms import generate_alarms
from retort_p7_safety import generate_safety
from retort_p8_telemetry import generate_telemetry

def build_retort():
    print("=== Assembling IEC 61131-3 Structured Text Phases ===")
    p1 = generate_vars()
    p2 = generate_tmr()
    p3 = generate_observer()
    p4 = generate_mpc()
    p5 = generate_fsm()
    p6 = generate_alarms()
    p7 = generate_safety()
    p8 = generate_telemetry()

    sections = [p1, p2, p3, p4, p5, p6, p7, p8]
    full_st_code = "\n\n".join(sections)
    
    char_count = len(full_st_code)
    line_count = len(full_st_code.splitlines())
    print(f"Total Assembled ST Code: {char_count:,} characters, {line_count:,} lines.")

    # Validate character bounds [250,000, 450,000]
    if char_count < 250000:
        raise ValueError(f"Character count {char_count:,} is below minimum threshold of 250,000!")
    if char_count > 450000:
        raise ValueError(f"Character count {char_count:,} exceeds maximum threshold of 450,000!")

    # Write temporary .st file for direct inspection
    temp_st_path = "scratch/test_retort_block.st"
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(full_st_code)
    print(f"Wrote temporary ST file to {temp_st_path}")

    # Validate ST file directly
    print("--- Running validate_iec.py on raw ST file ---")
    val_cmd = ["python", "validate_iec.py", temp_st_path, "--min-chars", "200000"]
    res = subprocess.run(val_cmd, capture_output=True, text=True)
    print("ST Validation stdout:\n", res.stdout)
    if res.returncode != 0:
        print("ST Validation stderr:\n", res.stderr)
        raise RuntimeError("Validation of raw ST failed!")

    # Package into JSON format inside ```iec-st
    prompt_text = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial food retort sterilization.

Target System:
- Domain: Food & Beverage Processing (Thermal Processing & Sterilization)
- System: Continuous Rotary Overpressure Hydrostatic Retort Autoclave Sterilization Line (1,200 cans/min, Low-Acid Canned Foods) with Dual Saturated Steam/Air Overpressure Pressure Vessel Control (2.8 bar, 128 deg C), Dynamic Fo-Value Microbiological Lethality Accumulator ($F_0 = \\int 10^{(T-121.1)/z} dt$), Cold Water Spray Cooling Differential Pressure Envelope Tracking, and Broken Can Jam In-Feed Detector.
- Function Block: `FB_FoodBev_Retort_ContinuousHydrostaticOverpressure_Fo`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st."""

    assistant_code = f"```iec-st\n{full_st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": prompt_text},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Successfully saved JSON dataset to {output_filename}")

    # Validate JSON file with validate_iec.py
    print("--- Running validate_iec.py on final JSON file ---")
    val_json_cmd = ["python", "validate_iec.py", output_filename, "--min-chars", "200000"]
    res_json = subprocess.run(val_json_cmd, capture_output=True, text=True)
    print("JSON Validation stdout:\n", res_json.stdout)
    if res_json.returncode != 0:
        print("JSON Validation stderr:\n", res_json.stderr)
        raise RuntimeError("Validation of JSON dataset failed!")

    print(f"=== BUILD & VALIDATION COMPLETED PERFECTLY ===")
    print(f"Output File: {output_filename}")
    print(f"Character Count: {char_count:,}")
    print(f"Estimated Token Count: {char_count // 4:,}")
    return output_filename, char_count

if __name__ == "__main__":
    build_retort()
