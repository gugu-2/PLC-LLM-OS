#!/usr/bin/env python3
"""
assemble_and_validate.py - Master Assembly & Validation Script for FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout
"""

import os
import sys
import json
import uuid
import subprocess
from pathlib import Path

# Add current folder to sys.path
sys.path.insert(0, str(Path(__file__).parent))

from p0_header_vars import generate_p0_header_vars
from p1_initialization import generate_p1_initialization
from p2_tmr_2oo3 import generate_p2_tmr_2oo3
from p3_state_space import generate_p3_state_space
from p4_mpc import generate_p4_mpc
from p5_packml_fsm import generate_p5_packml_fsm
from p6_alarms_safety_telemetry import generate_p6_alarms_safety_telemetry

def assemble_code() -> str:
    parts = [
        generate_p0_header_vars(),
        generate_p1_initialization(),
        generate_p2_tmr_2oo3(),
        generate_p3_state_space(),
        generate_p4_mpc(),
        generate_p5_packml_fsm(),
        generate_p6_alarms_safety_telemetry()
    ]
    return "\n".join(parts)

def main():
    print("=== Assembling FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout ===")
    code = assemble_code()
    char_count = len(code)
    line_count = len(code.splitlines())
    print(f"Total Structured Text: {char_count:,} characters, {line_count:,} lines.")

    # Save to .st file
    st_path = Path("scratch/pet_preform_takeout/FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout.st")
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(code)
    print(f"Saved ST code to {st_path}")

    # Validate ST file with validate_iec.py
    print("\n--- Running validate_iec.py on .st file ---")
    res_st = subprocess.run(
        [sys.executable, "validate_iec.py", str(st_path), "--min-chars", "350000", "--max-chars", "480000"],
        capture_output=True, text=True
    )
    print("ST Validation STDOUT:\n", res_st.stdout)
    if res_st.stderr:
        print("ST Validation STDERR:\n", res_st.stderr)
    if res_st.returncode != 0:
        print("FAILED ST validation! Aborting.")
        sys.exit(1)

    # Package into JSON
    user_prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and high-speed plastics packaging injection molding automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Plastics & Polymer Processing (128-Cavity PET Preform Injection Molding)
- **Target Asset**: 128-Cavity High-Speed PET Preform Injection Molding System (5,000 kN Electric Clamping Unit, Multi-Stage Servo Take-Out Robot with 4-Stage Post-Mold Cooling Blowpins & Internal Air Coolers, Dynamic Melt Temperature & Screw Recovery Plasticizing Control, Cavity Pressure Transfer Switchover, Core Water Flow/Temperature Balancing, and ISO 13849-1 Cat 4 PL e Safety Interlocks).
- **Target Function Block**: `FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[bar]`, `[deg C]`, `[kN]`, `[mm]`, `[mm/s]`, `[cm3]`, `[s]`, `[ms]`, `[%]`, `[rpm]`, `[L/min]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-shot SPC $C_{pk}$ buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/pet_preform_takeout/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""

    assistant_content = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    json_path = Path(f"data/swarm_raw/agent_{agent_id}.json")
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
    print(f"\nSaved Dataset JSON to {json_path} (File size: {json_path.stat().st_size:,} bytes)")

    # Validate JSON with validate_iec.py
    print("\n--- Running validate_iec.py on JSON file ---")
    res_json = subprocess.run(
        [sys.executable, "validate_iec.py", str(json_path), "--min-chars", "350000", "--max-chars", "480000"],
        capture_output=True, text=True
    )
    print("JSON Validation STDOUT:\n", res_json.stdout)
    if res_json.stderr:
        print("JSON Validation STDERR:\n", res_json.stderr)
    if res_json.returncode != 0:
        print("FAILED JSON validation! Aborting.")
        sys.exit(1)

    print("\nSUCCESS! Dataset validated and ready.")
    print(f"Final Agent JSON: {json_path.resolve()}")
    print(f"Agent ID: agent_{agent_id}")
    print(f"Character Count: {char_count:,}")

if __name__ == "__main__":
    main()
