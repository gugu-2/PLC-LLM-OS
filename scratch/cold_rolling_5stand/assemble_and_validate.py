#!/usr/bin/env python3
"""
assemble_and_validate.py
Assembles all 12 modules into FB_Metallurgy_ColdRolling_5StandTandemMill_DynamicAGC_AFC.st,
verifies exact parity, validates with validate_iec.py, and packages into data/swarm_raw/agent_<uuid>.json.
"""

import os
import sys
import uuid
import json
import re
import subprocess
from pathlib import Path

def main():
    part_files = [
        "scratch/cold_rolling_5stand/part0_header_io.st",
        "scratch/cold_rolling_5stand/part1_var.st",
        "scratch/cold_rolling_5stand/part2_safety_init.st",
        "scratch/cold_rolling_5stand/part3_tmr_2oo3.st",
        "scratch/cold_rolling_5stand/part4_sensor_bisra.st",
        "scratch/cold_rolling_5stand/part5_afc_shapemeter.st",
        "scratch/cold_rolling_5stand/part6_state_space.st",
        "scratch/cold_rolling_5stand/part7_mpc_optimization.st",
        "scratch/cold_rolling_5stand/part8_tension_thermal.st",
        "scratch/cold_rolling_5stand/part9_packml_fsm.st",
        "scratch/cold_rolling_5stand/part10_isa182_alarms.st",
        "scratch/cold_rolling_5stand/part11_spc_telemetry.st",
    ]

    print("Assembling parts in strict numerical order...")
    assembled_lines = []
    for pf in part_files:
        if not os.path.exists(pf):
            print(f"Error: missing part file {pf}")
            sys.exit(1)
        with open(pf, "r", encoding="utf-8") as f:
            content = f.read()
            assembled_lines.append(content)
            print(f"  + {pf}: {len(content):,} chars")

    full_st_code = "".join(assembled_lines)
    output_st_path = "scratch/cold_rolling_5stand/FB_Metallurgy_ColdRolling_5StandTandemMill_DynamicAGC_AFC.st"
    with open(output_st_path, "w", encoding="utf-8") as f:
        f.write(full_st_code)

    char_count = len(full_st_code)
    line_count = len(full_st_code.splitlines())
    print("\n" + "="*80)
    print(f"ASSEMBLED ST FILE: {output_st_path}")
    print(f"TOTAL CHARACTERS: {char_count:,}")
    print(f"TOTAL LINES:      {line_count:,}")
    print("="*80)

    # 1. Bounds check: 350,000 to 480,000 characters
    min_chars = 350000
    max_chars = 480000
    if char_count < min_chars:
        print(f"FAIL: Character count {char_count:,} is BELOW minimum {min_chars:,}")
        sys.exit(1)
    elif char_count > max_chars:
        print(f"FAIL: Character count {char_count:,} is ABOVE maximum {max_chars:,}")
        sys.exit(1)
    else:
        print(f"PASS: Character count {char_count:,} is inside target window [{min_chars:,}, {max_chars:,}]")

    # 2. Syntax & parity checks using validate_iec.py
    print("\nRunning validate_iec.py on assembled ST file...")
    cmd = [
        sys.executable,
        "validate_iec.py",
        output_st_path,
        "--min-chars", str(min_chars),
        "--max-chars", str(max_chars)
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print(res.stdout)
    if res.stderr:
        print("STDERR:", res.stderr)
    if res.returncode != 0:
        print(f"Validation FAILED with exit code {res.returncode}")
        sys.exit(1)

    # 3. Packaging into data/swarm_raw/agent_<uuid>.json
    print("\nPackaging into data/swarm_raw/agent_<uuid>.json...")
    user_prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and cold steel rolling mill automation.

Generate a massive, ultra-rigorous, production-ready, mathematically complete IEC 61131-3 Structured Text Function Block for:
- Asset: 5-Stand 6-High Tandem Cold Rolling Mill (TCM)
- Target: FB_Metallurgy_ColdRolling_5StandTandemMill_DynamicAGC_AFC
- Subsystems: Dynamic Hydraulic AGC (HAGC) with BISRA Mill Spring Model & Roll Eccentricity Filtering, Dynamic AFC with 32-Zone Shapemeter Roll & Orthogonal Legendre Polynomial Decomposition, Multivariable Inter-Stand Hydraulic Tension Levelling, 2D Work Roll Thermal Crown Diffusion Observer, ISO 13849-1 Category 4 PL e Dual-Channel Safety Perimeter Interlocks (<15 ms Fast Hydraulic Gap Opening), Receding-Horizon MPC (N=8) with unrolled Projected Gradient Descent, 2oo3 TMR Sensor Voting across 4 triads, 17-Stage Deterministic PackML FSM, ANSI/ISA-18.2 Multi-Tier Alarm Matrix, and Rolling 50-Coil SPC (Cp/Cpk)."""

    assistant_code = f"```iec-st\n{full_st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    json_path = f"data/swarm_raw/agent_{agent_id}.json"
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    json_size = os.path.getsize(json_path)
    print(f"Saved dataset record to {json_path} ({json_size:,} bytes)")

    # 4. Validating the generated JSON dataset
    print(f"\nValidating JSON file {json_path} with validate_iec.py...")
    cmd_json = [
        sys.executable,
        "validate_iec.py",
        json_path,
        "--min-chars", str(min_chars),
        "--max-chars", str(max_chars)
    ]
    res_json = subprocess.run(cmd_json, capture_output=True, text=True)
    print(res_json.stdout)
    if res_json.stderr:
        print("STDERR:", res_json.stderr)
    if res_json.returncode != 0:
        print(f"JSON Validation FAILED with exit code {res_json.returncode}")
        sys.exit(1)

    print("\n" + "="*80)
    print("ALL PIPELINE STAGES PASSED FLAWLESSLY WITH ZERO DEFECTS!")
    print(f"Agent Record File: {json_path}")
    print(f"Agent UUID: agent_{agent_id}")
    print(f"Code Characters: {char_count:,}")
    print("="*80)

if __name__ == "__main__":
    main()
