#!/usr/bin/env python3
"""
assemble_and_validate.py
Assembles all parts into FB_Metallurgy_Stamping_2500Ton_ActiveDieCushionTransfer.st,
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
        "scratch/transfer_press_diecushion/part0_header_io.st",
        "scratch/transfer_press_diecushion/part1_var.st",
        "scratch/transfer_press_diecushion/part2_safety_init.st",
        "scratch/transfer_press_diecushion/part3_tmr_2oo3.st",
        "scratch/transfer_press_diecushion/part4_cushion_tilt_transfer.st",
        "scratch/transfer_press_diecushion/part5_state_space.st",
        "scratch/transfer_press_diecushion/part6_mpc_optimization.st",
        "scratch/transfer_press_diecushion/part7_packml_fsm.st",
        "scratch/transfer_press_diecushion/part8_isa182_alarms.st",
        "scratch/transfer_press_diecushion/part9_spc_telemetry.st",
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
    output_st_path = "scratch/transfer_press_diecushion/FB_Metallurgy_Stamping_2500Ton_ActiveDieCushionTransfer.st"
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
    user_prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and heavy servo-hydraulic metal forming automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Heavy Metallurgy & Metal Forming (2,500-Ton Hydraulic Stamping Transfer Press)
- **Target Asset**: 2,500-Ton Hydraulic Multi-Stage Stamping Transfer Press with 8-Point Servo-Hydraulic Active Die Cushion (Independent 8-Point Dynamic Blankholder Force Profiling, Eccentric Off-Center Load Dynamic Tilt Compensation, Multi-Axis Electronic Transfer Servo Feeder Synchronization, Dynamic Tonnage Envelope & Hydraulic Relief Protection, and ISO 13849-1 Cat 4 PL e Safety Interlocks).
- **Target Function Block**: `FB_Metallurgy_Stamping_2500Ton_ActiveDieCushionTransfer`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Metallurgy_Stamping_2500Ton_ActiveDieCushionTransfer`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[kN]`, `[bar]`, `[mm]`, `[mm/s]`, `[spm]`, `[deg]`, `[deg C]`, `[ms]`, `[%]`, `[kW]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-stroke SPC C_{pk} buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/transfer_press_diecushion/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""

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
