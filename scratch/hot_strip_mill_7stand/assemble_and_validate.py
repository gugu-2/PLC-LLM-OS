#!/usr/bin/env python3
"""
assemble_and_validate.py
Assembles all 11 parts into FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC.st,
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
        "scratch/hot_strip_mill_7stand/part0_header_io.st",
        "scratch/hot_strip_mill_7stand/part1_var.st",
        "scratch/hot_strip_mill_7stand/part2_safety_cat4.st",
        "scratch/hot_strip_mill_7stand/part3_tmr_2oo3.st",
        "scratch/hot_strip_mill_7stand/part4_bisra_hagc.st",
        "scratch/hot_strip_mill_7stand/part5_looper_thermal_crown.st",
        "scratch/hot_strip_mill_7stand/part6_state_space.st",
        "scratch/hot_strip_mill_7stand/part7_mpc_optimizer.st",
        "scratch/hot_strip_mill_7stand/part8_packml_fsm.st",
        "scratch/hot_strip_mill_7stand/part9_isa182_alarms.st",
        "scratch/hot_strip_mill_7stand/part10_telemetry_spc.st",
    ]

    print("="*80)
    print("ASSEMBLING 11 MODULAR IEC 61131-3 STRUCTURED TEXT PARTS...")
    print("="*80)
    
    assembled_parts = []
    for pf in part_files:
        if not os.path.exists(pf):
            print(f"Error: missing part file {pf}")
            sys.exit(1)
        with open(pf, "r", encoding="utf-8") as f:
            content = f.read()
            assembled_parts.append(content)
            print(f"  + {pf:<60} : {len(content):>8,} chars")

    full_st_code = "".join(assembled_parts)
    output_st_path = "scratch/hot_strip_mill_7stand/FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC.st"
    with open(output_st_path, "w", encoding="utf-8") as f:
        f.write(full_st_code)

    char_count = len(full_st_code)
    line_count = len(full_st_code.splitlines())
    print("\n" + "="*80)
    print(f"ASSEMBLED ST FILE: {output_st_path}")
    print(f"TOTAL CHARACTERS:  {char_count:,}")
    print(f"TOTAL LINES:       {line_count:,}")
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
        print(f"PASS: Character count {char_count:,} is strictly inside target window [{min_chars:,}, {max_chars:,}]")

    # 2. In-memory Parity Audit
    print("\n--- IN-MEMORY PARITY AUDIT ---")
    lines = [l.strip() for l in full_st_code.strip().splitlines() if l.strip()]
    first_line = lines[0]
    last_line = lines[-1]
    print(f"First Line: {first_line}")
    print(f"Last Line:  {last_line}")
    assert first_line.startswith("FUNCTION_BLOCK FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC"), "First line mismatch!"
    assert last_line == "END_FUNCTION_BLOCK", "Last line mismatch!"

    open_comm = full_st_code.count("(*")
    close_comm = full_st_code.count("*)")
    print(f"Comments: (* = {open_comm:,} | *) = {close_comm:,}")
    assert open_comm == close_comm, f"Comment mismatch: {open_comm} != {close_comm}"

    # Remove comments for clean keyword parsing
    clean_code = re.sub(r'\(\*[\s\S]*?\*\)', ' ', full_st_code)
    clean_code = re.sub(r'\'[^\']*\'', "''", clean_code)

    ifs = len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean_code, re.IGNORECASE))
    end_ifs = len(re.findall(r'\bEND_IF\b', clean_code, re.IGNORECASE))
    cases = len(re.findall(r'\b(?<!END_)CASE\b', clean_code, re.IGNORECASE))
    end_cases = len(re.findall(r'\bEND_CASE\b', clean_code, re.IGNORECASE))
    fors = len(re.findall(r'\b(?<!END_)FOR\b', clean_code, re.IGNORECASE))
    end_fors = len(re.findall(r'\bEND_FOR\b', clean_code, re.IGNORECASE))

    print(f"IF: {ifs:,} | END_IF: {end_ifs:,}")
    print(f"CASE: {cases:,} | END_CASE: {end_cases:,}")
    print(f"FOR: {fors:,} | END_FOR: {end_fors:,}")

    assert ifs == end_ifs, f"IF/END_IF mismatch: {ifs} != {end_ifs}"
    assert cases == end_cases, f"CASE/END_CASE mismatch: {cases} != {end_cases}"
    assert fors == end_fors, f"FOR/END_FOR mismatch: {fors} != {end_fors}"
    print("PARITY AUDIT: 100% PERFECT MATCH!")

    # 3. Validate ST file directly with validate_iec.py
    print("\n" + "="*80)
    print("RUNNING validate_iec.py ON ASSEMBLED .st FILE...")
    print("="*80)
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

    # 4. Packaging into data/swarm_raw/agent_<uuid>.json
    print("\n" + "="*80)
    print("PACKAGING INTO data/swarm_raw/agent_<uuid>.json...")
    print("="*80)
    user_prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and hot steel strip rolling mill automation.

Generate a massive, ultra-rigorous, production-grade, mathematically exhaustive IEC 61131-3 Structured Text Function Block for:
- Commercial Domain: Heavy Metallurgy & Metal Forming (7-Stand Tandem Hot Strip Finishing Mill)
- Target Asset: Heavy Industrial 7-Stand Tandem Hot Strip Finishing Mill (Hydraulic Automatic Gauge Control AGC with High-Speed Servo Cylinders and Roll Force Load Cells, Dynamic Inter-Stand Hydraulic Looper Position & Strip Tension Observer, Continuous Work Roll Thermal Crown & Hydraulic Roll Bending Profile Calculation, Multi-Zone Inter-Stand Descaling & Strip Cooling Spray Manifolds, High-Speed Gamma Ray Thickness & Laser Strip Width Observers, and ISO 13849-1 Cat 4 PL e Safety Interlocks).
- Function Block Name: FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
- Complete with: BISRA Mill Spring Model, Backup Roll Eccentricity Resonant Filtering, Hitchcock Deformed Roll Flattening, Shida Hot Flow Stress Mechanics, 2D Radial-Axial 112-Node Work Roll Heat Diffusion & Legendre C2/C4 Crown Decomposition, MIMO Looper Torque & Tension Decoupling, Receding-Horizon MPC (N=8) with Unrolled Projected Gradient Descent (PGD), 2oo3 TMR Voting with Discrepancy Debounce Across 4 Critical Sensor Triads, 16-Stage Deterministic PackML FSM with Automated Strip Head Threading & Tailout Sequencer, ANSI/ISA-18.2 Multi-Tier Process Alarms, and 50-Coil SPC Cp/Cpk Capability Telemetry."""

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
        json.dump(record, f, indent=2, ensure_ascii=False)

    json_file_size = os.path.getsize(json_path)
    print(f"SUCCESS: Packaged JSON created at: {json_path}")
    print(f"JSON File Size: {json_file_size:,} bytes")

    # 5. Validate the packaged JSON with validate_iec.py
    print("\n" + "="*80)
    print("RUNNING validate_iec.py ON PACKAGED JSON DATASET...")
    print("="*80)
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
    print("ALL VALIDATION GATES PASSED PERFECTLY WITH ZERO ERRORS!")
    print(f"JSON Path:        {json_path}")
    print(f"ST Char Count:    {char_count:,}")
    print(f"ST Line Count:    {line_count:,}")
    print(f"IF/END_IF:        {ifs} / {end_ifs}")
    print(f"CASE/END_CASE:    {cases} / {end_cases}")
    print(f"FOR/END_FOR:      {fors} / {end_fors}")
    print(f"Comment Parity:   {open_comm} / {close_comm}")
    print("="*80)

if __name__ == "__main__":
    main()
