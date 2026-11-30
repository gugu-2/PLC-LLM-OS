# scratch/save_and_validate_chassis.py
import json
import uuid
import sys
import subprocess
from pathlib import Path
from build_chassis_nutrunner import generate_code

prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Automotive & Commercial Vehicles (Chassis & Axle Assembly)
- Target System: Automotive Chassis & Subframe Multi-Spindle High-Precision Electric DC Nutrunner Coordinated Tightening Station (VDI/VDE 2862 Cat A Safety-Critical Joint Bolting with Yield-Point Gradient Detection).
- Target Function Block Name: FB_Automotive_Chassis_MultiSpindleTorqueAngleFastening

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Multi-spindle angular velocity [rad/s] ($x_1$), bolt elastic elongation [um] ($x_2$), applied dynamic torque [N*m] ($x_3$), and reaction arm vibration deflection [mm] ($x_4$).
   - VDI/VDE 2862 Cat A fastening dynamics: Explicit torque-rate gradient $dT/d\theta$ calculation to detect snug torque point, elastic deformation zone, and plastic yield onset.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with servo nutrunner speed profiling and torque overshoot damping.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 strain gauge bridge torque transducers per spindle, 3 dual-track optical resolvers for angle, and 3 reaction force piezo load cells.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Tool Engagement/Find Thread, Reverse Spin Cross-Thread Check, Run-Down Rapid Approach, Snug Torque Detection, Angle Reference Zeroing, Elastic Gradient Monitoring, Final Angle Step, Yield Point Cutoff Verification, Post-Torque Relaxation Settle, Vision Barcode Cross-Check, Part Release Unclamp, and Joint Rejection Reverse Out.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on final torque, final angle, cross-thread detection, stripped thread detection, and stick-slip friction. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Automotive_Chassis_MultiSpindleTorqueAngleFastening`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `.

### EXECUTION PROCEDURE:
1. Generate the complete Structured Text code.
2. Write a Python script to save the dataset to `data/swarm_raw/agent_<uuid>.json` formatted as `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
3. Run `python validate_iec.py data/swarm_raw/agent_<uuid>.json` to ensure 0 errors.
4. Report completion to parent with: `EVOLUTION COMPLETE: Chassis Multi-Spindle Torque-Angle Fastening` including character count and validation audit."""

st_code = generate_code()
code_content = f"```iec-st\n{st_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": prompt},
        {"role": "assistant", "content": code_content}
    ]
}

agent_id = uuid.uuid4().hex[:8]
output_file = Path(f"data/swarm_raw/agent_{agent_id}.json")
output_file.parent.mkdir(parents=True, exist_ok=True)

with open(output_file, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"Dataset successfully created and saved to: {output_file}")
print(f"Structured Text character length: {len(st_code):,} characters")
print(f"Dataset JSON file size: {output_file.stat().st_size:,} bytes")

# Run validate_iec.py on the generated JSON file
cmd = [sys.executable, "validate_iec.py", str(output_file)]
res = subprocess.run(cmd, capture_output=True, text=True)
print("Validator stdout:\n", res.stdout)
if res.stderr:
    print("Validator stderr:\n", res.stderr)
print(f"Validator Return Code: {res.returncode}")

if res.returncode != 0:
    print("VALIDATION FAILED!")
    sys.exit(1)
else:
    print("VALIDATION SUCCEEDED WITH 0 ERRORS!")
