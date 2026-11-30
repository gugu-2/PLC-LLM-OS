# scratch/prismatic_electrolyte_fill/package_dataset.py
# -*- coding: utf-8 -*-
import json
import uuid
import os
import subprocess

def package_and_validate():
    current_dir = os.path.dirname(os.path.abspath(__file__))
    st_path = os.path.join(current_dir, "temp_ev_battery.st")
    with open(st_path, "r", encoding="utf-8") as f:
        raw_st = f.read()

    prompt_text = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and electric vehicle battery cell manufacturing automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Automotive & EV Battery Manufacturing (Prismatic Cell Electrolyte Vacuum Filling & Degassing)
- **Target Asset**: High-Speed EV Battery Prismatic Cell Electrolyte Multi-Stage Vacuum Injection & Centrifugal Degassing Station (Deep Vacuum < 1 mbar Evacuation, High-Precision Coriolis Mass Flow Electrolyte Dosing, Positive Pressure N2 Soak Dwell, In-Situ Ultrasonic Wetting Degree Observer, Automated Rubber Ball Plug Sealing, Glovebox Hazardous Gas Purge, and ISO 13849-1 Cat 4 PL e Interlocks).
- **Target Function Block**: `FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```iec-st
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[mbar]`, `[g]`, `[g/s]`, `[bar]`, `[deg C]`, `[mm]`, `[kHz]`, `[ms]`, `[%]`, `[ppm]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices (A, B, C, D), unrolled receding-horizon MPC (N=8), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-cell SPC C_pk buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/prismatic_electrolyte_fill/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""

    code_content = f"```iec-st\n{raw_st}\n```"

    record = {
        "messages": [
            {"role": "user", "content": prompt_text},
            {"role": "assistant", "content": code_content}
        ]
    }

    raw_dir = os.path.abspath(os.path.join(current_dir, "..", "..", "data", "swarm_raw"))
    os.makedirs(raw_dir, exist_ok=True)
    agent_uuid = uuid.uuid4().hex[:8]
    json_path = os.path.join(raw_dir, f"agent_{agent_uuid}.json")

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Successfully packaged dataset to: {json_path}")
    print(f"File size on disk: {os.path.getsize(json_path)} bytes")

    # Run validation against JSON file
    root_dir = os.path.abspath(os.path.join(current_dir, "..", ".."))
    validator_path = os.path.join(root_dir, "validate_iec.py")
    cmd = ["python", validator_path, json_path, "--min-chars", "350000", "--max-chars", "480000"]
    print(f"Running validator on JSON: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("Validator Output:\n", res.stdout)
    if res.stderr:
        print("Validator STDERR:\n", res.stderr)
    if res.returncode != 0:
        print(f"ERROR: Validator failed with return code {res.returncode}")
        sys.exit(1)
    else:
        print(f"PERFECT! JSON validated successfully with 0 errors!")

    return json_path, agent_uuid

if __name__ == '__main__':
    package_and_validate()
