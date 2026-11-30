#!/usr/bin/env python3
"""
scripts/save_blowmolding_dataset.py
Saves the dataset to data/swarm_raw/agent_<uuid>.json and runs validation
"""

import sys
import os
import json
import uuid
import subprocess

# Ensure root directory is on sys.path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))
from scripts.generate_blowmolding_full import generate_full_st

user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: Plastics & Polymer Processing
- Specific System: Continuous Multi-Layer Extrusion Blow Molding Machine with 100-Point Dynamic Parison Wall Thickness Electro-Hydraulic Servo Tooling & In-Mold Labeling (IML)
- Target Function Block: `FB_Plastics_BlowMolding_100PointParisonServo`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 4x4 Discrete State-Space Matrices (A, B, C, D) for electro-hydraulic parison servo-valve spool position [mm], die gap clearance [um], parison melt sag velocity [mm/s], and parison pinch-off compression: x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon MPC quadratic cost approximation for dynamic 100-point parison profile spline interpolation, weight distribution error minimization, and bottle bottle blow pin pre-blow/high-blow pressure curves.
   - 2oo3 Triple Modular Redundancy (TMR) voting logic on LVDT servo tooling position transducers with discrepancy timers.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 0.5 bar / 5.0 um deadband hysteresis).
   - 12-stage PackML FSM (PARISON_EXTRUDE_ACCEL, 100POINT_PROFILE_EXECUTE, MOLD_CARRIAGE_SHUTTLE, BOTTOM_PINCH_LOCK, PRE_BLOW_AIR, HIGH_BLOW_PRESSURE_HOLD, COOLING_EXHAUST, DE_FLASH_TRIM, MOLD_OPEN_STRIP, PART_GRIPPER_TRANSFER, IML_ROBOT_LOAD, CYCLE_COMPLETE, etc.).
2. **SI Physical Units**:
   - Bracketed engineering units on all analog variables: `[bar]`, `[um]`, `[mm]`, `[mm/s]`, `[deg C]`, `[g]`, `[ms]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;.
   - First line: `FUNCTION_BLOCK FB_Plastics_BlowMolding_100PointParisonServo`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 80,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

raw_code = generate_full_st()
assistant_content = f"```iec-st\n{raw_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": user_prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

agent_id = uuid.uuid4().hex[:8]
filename = f"data/swarm_raw/agent_{agent_id}.json"

os.makedirs("data/swarm_raw", exist_ok=True)
with open(filename, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"SAVED_FILE:{filename}")
print(f"RAW_ST_CHARS:{len(raw_code)}")
print(f"ASSISTANT_CONTENT_CHARS:{len(assistant_content)}")

# Run validation command
val_result = subprocess.run([sys.executable, "validate_iec.py", filename], capture_output=True, text=True)
print("VALIDATION OUTPUT:")
print(val_result.stdout)
if val_result.stderr:
    print("VALIDATION STDERR:")
    print(val_result.stderr)
if val_result.returncode != 0:
    print(f"Validation failed with code {val_result.returncode}")
    sys.exit(1)
else:
    print("VALIDATION PASSED PERFECTLY!")
