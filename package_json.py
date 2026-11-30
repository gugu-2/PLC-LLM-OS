# package_json.py
import json
import uuid
import os
import subprocess

from header import get_header
from declarations import get_declarations
from phase1_tmr import get_phase1
from phase2_statespace import get_phase2
from phase3_mpc import get_phase3
from phase4_hotrunner import get_phase4
from phase5_fsm import get_phase5
from phase6_alarms import get_phase6

header = get_header()
decl = get_declarations()
p1 = get_phase1()
p2 = get_phase2()
p3 = get_phase3()
p4 = get_phase4()
p5 = get_phase5()
p6 = get_phase6()

code_parts = [header, decl, p1, p2, p3, p4, p5, p6]
full_code = "\n".join(code_parts)

user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Plastics & Polymers Processing (Beverage Packaging & Preform Manufacturing)
- Target System: 96-Cavity High-Speed PET Bottle Preform Injection Molding Machine with 96-Zone Hot Runner Dynamic Thermal Balancing, Cavity Pressure V/P Transfer, and 3-Stage Robot Cooling Take-Out Plate.
- Target Function Block Name: FB_Plastics_PETPreform_96CavityHotRunnerBalancing

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Hydraulic injection piston velocity ($x_1$ [mm/s]), mold cavity average melt pressure ($x_2$ [bar]), hot runner manifold average temperature ($x_3$ [deg C]), and robot take-out preform skin temperature ($x_4$ [deg C]).
   - Cross-coupling thermal balance: 96-zone thermal interaction decoupling between hot runner nozzle tips, manifold blocks, and sprue heater.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with proportional hydraulic injection servovalve slew rate limiting and V/P transfer cushion control.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 cavity pressure transducers in diagnostic cavities (Cavity #1, #48, #96), 3 hydraulic cylinder head pressure transducers, and 3 mold clamp toggle strain sensors (up to 5,000 kN).
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Mold Safety Clamp Close, High-Tonnage Lockup (5,000 kN), Injection First-Stage Velocity Profiling, Cavity Pressure Switchover (V/P Transfer), Second-Stage Dynamic Pack/Hold, Plasticizing Screw Recovery & Decompression, Mold Breakaway Open, Robot 3-Stage Cooling Plate Entry, Vacuum Preform Transfer, Robot Retract to Clear Interlock, Core Pin Water Chilling, Ejection Forward, and Emergency Melt Leak Detection Abort.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on cavity pressure overshoot, cushion position variance, hot runner zone temperature deviation, cycle time drift, and mold water circuit flow. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Plastics_PETPreform_96CavityHotRunnerBalancing`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `.

### EXECUTION PROCEDURE:
1. Generate the complete Structured Text code.
2. Write a Python script to save the dataset to `data/swarm_raw/agent_<uuid>.json` formatted as `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
3. Run `python validate_iec.py data/swarm_raw/agent_<uuid>.json` to ensure 0 errors.
4. Report completion to parent with: `EVOLUTION COMPLETE: 96-Cavity PET Preform Hot Runner Balancing` including character count and validation audit."""

assistant_content = f"```iec-st\n{full_code.strip()}\n```"

record = {
    "messages": [
        {"role": "user", "content": user_prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

agent_id = uuid.uuid4().hex[:8]
output_filename = f"data/swarm_raw/agent_{agent_id}.json"

os.makedirs("data/swarm_raw", exist_ok=True)
with open(output_filename, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"Dataset saved to: {output_filename}")
print(f"Total assistant content characters: {len(assistant_content):,}")
print(f"Total raw ST code characters: {len(full_code.strip()):,}")

res = subprocess.run(["python", "validate_iec.py", output_filename], capture_output=True, text=True)
print("Validator stdout:\n", res.stdout)
if res.stderr:
    print("Validator stderr:\n", res.stderr)
print("Validator exit code:", res.returncode)
