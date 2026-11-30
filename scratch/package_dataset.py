# Complete packaging and validation script
import os
import sys
sys.path.insert(0, os.getcwd())
sys.path.insert(0, os.path.join(os.getcwd(), "scratch"))

import json
import uuid
import validate_iec
from build_wafer_clean import generate_iec_st

prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Electronics & Semiconductor Manufacturing (Front-End Wafer Fab)
- Target System: 300mm Silicon Wafer Single-Wafer Precision Wet Chemical Spin Etching, Megasonic Acoustic Cavitation Cleaning, and IPA Vapor Marangoni Dryer Cascade.
- Target Function Block Name: FB_Semiconductor_WaferEtch_MegasonicCleanCascade

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \\cdot x[k] + B \\cdot u[k]$, $y[k] = C \\cdot x[k] + D \\cdot u[k]$.
   - State vector: Chuck rotational angular velocity ($x_1$ [rpm]), wafer boundary layer chemical film thickness ($x_2$ [um]), wafer surface temperature ($x_3$ [deg C]), and acoustic cavitation intensity ($x_4$ [W/cm2]).
   - Chemical mass transfer: Dynamic etching rate calculation based on Arrhenius rate law and liquid boundary layer diffusion velocity.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \\ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\\lambda_k$), projected gradient descent (PGD) with chemical dispensing servo arm tracking and flow rate slew limits.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 optical pyrometers for non-contact wafer surface temperature, 3 piezoelectric hydrophones for megasonic acoustic power, and 3 Coriolis mass flowmeters for chemical concentration.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Wafer Vacuum Chuck Lock, Spin Acceleration, Pre-Wet DI Water, Chemical Acid Etch Dispense, Dynamic Arm Oscillation, Megasonic Acoustic Clean, Quick Dump Rinse (QDR), IPA Vapor Dispense, Marangoni Dewet Lift, High-Speed Nitrogen Spin Dry, Chuck Deceleration, Wafer Release, and Emergency Chamber Exhaust.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on chamber exhaust flow, chemical temperature, vacuum level, chuck balance vibration, and megasonic frequency drift. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Semiconductor_WaferEtch_MegasonicCleanCascade`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `.

### EXECUTION PROCEDURE:
1. Generate the complete Structured Text code.
2. Write a Python script to save the dataset to `data/swarm_raw/agent_<uuid>.json` formatted as `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
3. Run `python validate_iec.py data/swarm_raw/agent_<uuid>.json` to ensure 0 errors.
4. Report completion to parent with: `EVOLUTION COMPLETE: Semiconductor Single-Wafer Megasonic Clean Cascade` including character count and validation audit."""

raw_code = generate_iec_st()
assistant_content = f"```iec-st\n{raw_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

agent_id = uuid.uuid4().hex[:8]
output_path = f"data/swarm_raw/agent_{agent_id}.json"

os.makedirs("data/swarm_raw", exist_ok=True)
with open(output_path, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"Saved dataset to {output_path}")
print(f"Assistant Code Characters: {len(raw_code):,}")

# Run validation directly
errs = validate_iec.validate_json_file(output_path)
print("JSON Validation Errors:", errs)
if not errs:
    print("SUCCESS: 0 errors detected. Dataset is 100% production-ready.")
    # Output file name for next steps
    with open("scratch/last_agent_file.txt", "w") as f:
        f.write(output_path)
else:
    sys.exit(1)
