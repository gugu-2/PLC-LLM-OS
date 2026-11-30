# scratch/save_and_validate_dataset.py
import json
import uuid
import sys
from pathlib import Path

# Read generated ST code
st_code = Path("scratch/FB_Automotive_PaintShop_RotaryBellAtomizer.st").read_text(encoding="utf-8")

user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: Automotive & Commercial Vehicles (Automotive Coating & Paint Shop)
- Specific System: Automated Car Body Paint Shop High-Speed Rotary Bell Electrostatic Atomizer with Dynamic Cloud Shaping Air (Inner/Outer) & Micro-Dosing Gear Pump Flow Closed-Loop Control
- Target Function Block: `FB_Automotive_PaintShop_RotaryBellAtomizer`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 4x4 Discrete State-Space Matrices (A, B, C, D) for air-turbine bell speed [rpm] (up to 70,000 rpm), high-voltage cascade electrostatics [-kV] (up to -90 kV), shaping air shroud pressure [bar], and paint fluid film thickness on bell cup [um]: x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon MPC quadratic cost approximation for dynamic bell speed overshoot prevention, droplet Sauter Mean Diameter (SMD < 25 um) regulation, and electrostatic wrap-around transfer efficiency optimization.
   - 2oo3 Triple Modular Redundancy (TMR) voting logic on bell turbine magnetic pickup speed sensors and electrostatic current feedback (-uA) with discrepancy timers.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 500 rpm / 2.0 kV deadband hysteresis).
   - 12-stage PackML FSM (STANDBY_PURGE, COLOR_CHANGE_VALVE_FLUSH, SOLVENT_RINSE, AIR_DRY, HIGH_VOLTAGE_RAMP, TURBINE_SPEED_ACCEL, SHAPING_AIR_STABILIZE, FLUID_GEAR_PUMP_ENGAGE, ROBOT_TRAJECTORY_SPRAY, INTER_COAT_FLASH_OFF, HV_DISCHARGE, CYCLE_COMPLETE, etc.).
2. **SI Physical Units**:
   - Bracketed engineering units on all analog variables: `[rpm]`, `[kV]`, `[uA]`, `[bar]`, `[cc/min]`, `[um]`, `[NL/min]`, `[ms]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;.
   - First line: `FUNCTION_BLOCK FB_Automotive_PaintShop_RotaryBellAtomizer`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 80,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

assistant_content = f"```iec-st\n{st_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": user_prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

agent_uuid = uuid.uuid4().hex[:8]
target_filename = f"data/swarm_raw/agent_{agent_uuid}.json"

Path("data/swarm_raw").mkdir(parents=True, exist_ok=True)
with open(target_filename, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"SAVED_FILE:{target_filename}")
print(f"ST_CHAR_COUNT:{len(st_code)}")
print(f"TOTAL_JSON_BYTES:{Path(target_filename).stat().st_size}")
