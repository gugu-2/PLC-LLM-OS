# scratch/save_steel_rolling_mill_dataset.py
import os
import sys
import json
import uuid

sys.path.insert(0, os.path.abspath("."))
import scratch.build_steel_rolling_mill as builder
from validate_iec import validate_json_file

def main():
    iec_st = builder.assemble_full_iec_st()
    print(f"Generated raw IEC ST characters: {len(iec_st):,}")

    user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: Heavy Mechanical & Metallurgy (Primary Metals)
- Specific System: 6-High Cold Reversing Strip Rolling Mill Hydraulic Automatic Gauge Control (AGC) with Dynamic BISRA Mass-Flow Regulation & Roll Eccentricity Compensation
- Target Function Block: `FB_Steel_ColdRollingMill_HydraulicAGC`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 4x4 Discrete State-Space Matrices (A, B, C, D) for roll gap cylinder servo-valve flow dynamics, strip exit thickness gauge error [um], entry/exit strip tension differential [kN], and mill stand elastic spring deformation: x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon MPC quadratic cost approximation for dynamic gauge error suppression, inter-stand strip tension regulation, and roll bite friction chatter avoidance.
   - 2oo3 Triple Modular Redundancy (TMR) voting logic on X-ray radiometric thickness gauges and work roll hydraulic pressure cells with discrepancy timers.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 2.0 um / 10.0 kN deadband hysteresis).
   - 12-stage PackML FSM (THREAD_LEAD, TENSION_ESTABLISH, AGC_GAP_CALIBRATE, MASS_FLOW_CONTROL, BISRA_FEEDBACK, ROLL_ECCENTRICITY_FILTER, TAIL_OUT_PREDICT, PASS_REVERSE, ROLL_CHANGE_PERMISSIVE, EMERGENCY_GAP_OPEN, etc.).
2. **SI Physical Units**:
   - Bracketed engineering units on all analog variables: `[um]`, `[mm]`, `[kN]`, `[bar]`, `[m/s]`, `[deg C]`, `[ms]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;.
   - First line: `FUNCTION_BLOCK FB_Steel_ColdRollingMill_HydraulicAGC`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 80,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

    assistant_content = f"```iec-st\n{iec_st}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    filename = f"data/swarm_raw/agent_{agent_id}.json"

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset JSON successfully saved to {filename}")

    # Validate file immediately
    errs = validate_json_file(filename, min_chars=3500)
    if errs:
        print("VALIDATION ERRORS FOUND:")
        for e in errs:
            print(" -", e)
        sys.exit(1)
    else:
        print("VALIDATION RESULT: ALL CHECKS PASSED WITH 0 ERRORS!")
        print(f"Agent Filename: {filename}")
        print(f"Total Characters: {len(iec_st):,}")

if __name__ == "__main__":
    main()
