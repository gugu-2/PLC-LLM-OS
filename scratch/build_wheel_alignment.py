# scratch/build_wheel_alignment.py
"""
Assembly, Validation, and Dataset Export Script for:
FB_Automotive_Chassis_WheelAlignment_ADASCalibrationCell
"""

import sys
import os
import json
import uuid
import subprocess

# Ensure scratch directory is in path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from align_p1_vars import generate_vars
from align_p2_tmr import generate_tmr
from align_p3_observer import generate_observer
from align_p4_mpc import generate_mpc
from align_p5_fsm import generate_fsm
from align_p6_alarms import generate_alarms
from align_p7_safety import generate_safety
from align_p8_telemetry import generate_telemetry

def build_code():
    print("Generating Phase 1 (Vars)...")
    p1 = generate_vars()
    print(f"  Phase 1 size: {len(p1):,} chars")

    print("Generating Phase 2 (TMR)...")
    p2 = generate_tmr()
    print(f"  Phase 2 size: {len(p2):,} chars")

    print("Generating Phase 3 (Observer)...")
    p3 = generate_observer()
    print(f"  Phase 3 size: {len(p3):,} chars")

    print("Generating Phase 4 (MPC)...")
    p4 = generate_mpc()
    print(f"  Phase 4 size: {len(p4):,} chars")

    print("Generating Phase 5 (FSM)...")
    p5 = generate_fsm()
    print(f"  Phase 5 size: {len(p5):,} chars")

    print("Generating Phase 6 (Alarms)...")
    p6 = generate_alarms()
    print(f"  Phase 6 size: {len(p6):,} chars")

    print("Generating Phase 7 (Safety)...")
    p7 = generate_safety()
    print(f"  Phase 7 size: {len(p7):,} chars")

    print("Generating Phase 8 (Telemetry & SPC)...")
    p8 = generate_telemetry()
    print(f"  Phase 8 size: {len(p8):,} chars")

    full_code = "\n\n".join([p1, p2, p3, p4, p5, p6, p7, p8])
    print(f"\nTotal Assembled IEC 61131-3 Code: {len(full_code):,} characters")
    return full_code

def main():
    code = build_code()

    # Save to temporary .st file for validation
    temp_st_path = os.path.join(os.path.dirname(__file__), "temp_wheel_alignment.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(code)
    print(f"Saved temporary ST file to {temp_st_path}")

    # Run validate_iec.py on the code
    val_cmd = ["python", "validate_iec.py", temp_st_path, "--min-chars", "250000", "--max-chars", "450000"]
    print(f"Running validation: {' '.join(val_cmd)}")
    res = subprocess.run(val_cmd, capture_output=True, text=True)
    print("Validator STDOUT:\n", res.stdout)
    if res.stderr:
        print("Validator STDERR:\n", res.stderr)

    if res.returncode != 0:
        print("VALIDATION FAILED on ST file!")
        sys.exit(1)

    print("ST File Validation PASSED with 0 errors!")

    # Format the prompt and record
    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial automotive chassis wheel alignment and ADAS calibration automation.

Target System:
- Domain: Automotive & Commercial Vehicles (Vehicle End-of-Line Chassis & Sensor Testing)
- System: Automated Automotive 4-Wheel Dynamic Laser Alignment & ADAS Radar/Camera Active Calibration Cell (Toe, Camber, Caster, Thrust Angle +/- 0.01 deg, Vehicle Ride Height LVDTs) with 4 Pneumatic Floating Turntables (Dual-Axis Load Cell Strain Gauges), 3D Multi-Camera Optical Wheel Clamps, High-Precision Multi-Axis Servo Gantry for 77 GHz Forward Radar Doppler Target Simulator & Windshield ADAS Camera Vision Pattern, and CAN-FD / DoIP Electric Power Steering (EPS) Steering Angle Sensor (SAS) Zero-Center Calibration Handshake.
- Function Block: `FB_Automotive_Chassis_WheelAlignment_ADASCalibrationCell`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st."""

    assistant_content = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    output_dir = os.path.abspath("data/swarm_raw")
    os.makedirs(output_dir, exist_ok=True)
    output_json_path = os.path.join(output_dir, f"agent_{agent_id}.json")

    with open(output_json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSuccessfully wrote JSON dataset to: {output_json_path}")
    print(f"JSON File size: {os.path.getsize(output_json_path):,} bytes")

    # Validate JSON file with validate_iec.py
    val_json_cmd = ["python", "validate_iec.py", output_json_path, "--min-chars", "250000", "--max-chars", "450000"]
    print(f"Running validation on JSON: {' '.join(val_json_cmd)}")
    res_json = subprocess.run(val_json_cmd, capture_output=True, text=True)
    print("Validator STDOUT:\n", res_json.stdout)
    if res_json.stderr:
        print("Validator STDERR:\n", res_json.stderr)

    if res_json.returncode != 0:
        print("VALIDATION FAILED on JSON file!")
        sys.exit(1)

    print(f"\n*** COMPLETE VALIDATION SUCCESS ***")
    print(f"Agent UUID: {agent_id}")
    print(f"Total Character Count: {len(code):,} characters")
    print(f"JSON Path: {output_json_path}")

if __name__ == "__main__":
    main()
