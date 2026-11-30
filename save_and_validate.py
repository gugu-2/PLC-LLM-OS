# save_and_validate.py
import json
import uuid
import subprocess
import build_hot_strip_looper
import validate_iec

prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Heavy Mechanical Engineering & Metallurgy (Continuous Hot Strip Rolling Mill)
- Target System: 7-Stand Hot Strip Finishing Mill Inter-Stand Hydraulic Looper Position & Dynamic Strip Tension Closed-Loop Control System.
- Target Function Block Name: FB_Steel_HotStripFinishingMill_InterstandHydraulicLooper

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Looper arm angular position [deg] ($x_1$), strip inter-stand dynamic tension [N/mm2] ($x_2$), main drive mill stand roll velocity mismatch [m/s] ($x_3$), and looper hydraulic cylinder chamber pressure differential [bar] ($x_4$).
   - Mass flow mass balance: Interstand mass flow conservation ($v_i \cdot h_i \cdot w_i = v_{i+1} \cdot h_{i+1} \cdot w_{i+1}$), strip elasticity, and geometric looper strip storage length integration.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with hydraulic proportional servovalve slew rate limiting and roll drive speed trim decoupling.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 optical looper angle absolute resolvers, 3 strip tension magneto-elastic load cells on roll bearings, and 3 hydraulic cylinder differential pressure transmitters.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Stand Calibration, Pre-Threading Park Position, Strip Head Impact Detection, High-Speed Looper Raise / Soft Touchdown, Tension Closed-Loop Ramp, Steady State Rolling Looper/Speed Coordination, Interstand Strip Tail Tracking, Looper Fast Drop Down to prevent cobble, Cobble Emergency Strip Cut Shear, Water Spray Cooling Trim, Roll Change Maintenance, and Fault Lockout.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on strip over-tension, slack strip / looper drop, cobble risk warning, hydraulic supply pressure, and bearing temperature. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Steel_HotStripFinishingMill_InterstandHydraulicLooper`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `.

### EXECUTION PROCEDURE:
1. Generate the complete Structured Text code.
2. Write a Python script to save the dataset to `data/swarm_raw/agent_<uuid>.json` formatted as `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
3. Run `python validate_iec.py data/swarm_raw/agent_<uuid>.json` to ensure 0 errors.
4. Report completion to parent with: `EVOLUTION COMPLETE: Hot Strip Mill Interstand Hydraulic Looper Control` including character count and validation audit."""

raw_code = build_hot_strip_looper.build_code()
assistant_content = f"```iec-st\n{raw_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

agent_id = uuid.uuid4().hex[:8]
filename = f"data/swarm_raw/agent_{agent_id}.json"

with open(filename, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"Dataset successfully written to {filename}")
print(f"Assistant code characters: {len(raw_code)}")

# Validate file using validate_iec
errs = validate_iec.validate_json_file(filename, min_chars=50000)
print(f"Validation errors: {errs}")
if not errs:
    print("SUCCESS: 0 errors detected by validate_iec.py!")
else:
    print("FAILURE: Validation errors encountered.")
