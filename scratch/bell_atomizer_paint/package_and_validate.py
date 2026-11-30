"""
package_and_validate.py - Packages the assembled Structured Text Function Block into
data/swarm_raw/agent_<uuid>.json and runs validate_iec.py.
"""

import os
import sys
import uuid
import json
import subprocess

def main():
    st_file = "scratch/bell_atomizer_paint/FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne.st"
    if not os.path.exists(st_file):
        print(f"Error: {st_file} does not exist.")
        sys.exit(1)
        
    with open(st_file, "r", encoding="utf-8") as f:
        st_code = f.read().strip()
        
    char_count = len(st_code)
    line_count = len(st_code.splitlines())
    print(f"Read ST code: {char_count:,} characters, {line_count:,} lines.")
    
    if char_count < 350000 or char_count > 480000:
        print(f"ERROR: Character count {char_count:,} is outside the [350,000, 480,000] range!")
        sys.exit(1)
        
    user_prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and automotive robotic paint shop automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Automotive & Commercial Vehicles (Robotic Paint Shop Electrostatic Bell Atomizer)
- **Target Asset**: Automotive Automated Robotic Paint Shop Spray Booth with High-Transfer-Efficiency Rotary Bell Atomizer (High-Speed Air-Bearing Turbine Rotary Bell Cup spinning up to 70,000 rpm, Cascaded 90 kV Internal Electrostatic Charging Generator with Micro-Spark Arc Quenching, Dual-Component Waterborne Basecoat/Clearcoat Closed-Loop Gear Pump Dosing with Coriolis Flow Feedback, Downdraft Recirculating Airflow Velocity & Dry/Wet Bulb Humidity Stabilization, Fast Color Change Manifold with Solvent Purge & Eco-Shaping Air Rings, and Cat 4 PL e Explosion-Proof Interlocks).
- **Target Function Block**: `FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[bar]`, `[deg C]`, `[rpm]`, `[cc/min]`, `[m/s]`, `[-kV]`, `[uA]`, `[Ohm]`, `[mm]`, `[%RH]`, `[mN/m]`, `[kg/m3]`, `[mPa*s]`, `[s]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic across 4 sensor triads, 17-state PackML FSM with Fast Color Change sub-sequence, ANSI/ISA-18.2 multi-tiered alarm matrix (64 dedicated alarms: HH, H, L, LL), ISO 13849-1 Cat 4 PL e safety interlocks with micro-spark arc quenching, and 32-bit telemetry with rolling 50-panel SPC $C_{pk}$ buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/bell_atomizer_paint/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""

    assistant_content = f"```iec-st\n{st_code}\n```"
    
    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    
    agent_id = uuid.uuid4().hex[:8]
    out_dir = "data/swarm_raw"
    os.makedirs(out_dir, exist_ok=True)
    out_path = os.path.join(out_dir, f"agent_{agent_id}.json")
    
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
        
    print(f"Saved dataset record to {out_path}")
    
    # Run validation on the JSON file
    cmd = [sys.executable, "validate_iec.py", out_path, "--min-chars", "350000", "--max-chars", "480000"]
    print(f"Running command: {' '.join(cmd)}")
    proc = subprocess.run(cmd, capture_output=True, text=True)
    print("STDOUT:\n", proc.stdout)
    if proc.stderr:
        print("STDERR:\n", proc.stderr)
        
    if proc.returncode != 0:
        print("VALIDATION FAILED!")
        sys.exit(proc.returncode)
        
    print("SUCCESS: JSON dataset successfully created and validated!")
    print(f"AGENT_FILE={out_path}")
    print(f"CHAR_COUNT={char_count}")
    print(f"LINE_COUNT={line_count}")

if __name__ == "__main__":
    main()
