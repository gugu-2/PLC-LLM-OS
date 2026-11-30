# save_and_validate_dataset.py
import json
import uuid
import subprocess
import sys
from pathlib import Path
import generate_gigacasting_st

prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Mechanical Engineering & Heavy Machinery (Automotive Aluminum High-Pressure Die Casting / Gigacasting)
- Target System: 4,500-Ton Gigacasting High-Pressure Die Casting (HPDC) Machine with Real-Time Closed-Loop Shot Sleeve Injection Hydraulic Servovalve Profiling & Dynamic Intensification Pressure Control.
- Target Function Block Name: FB_Mechanical_DieCastingCell_RealTimeShotInjectionControl

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Hydraulic shot cylinder piston velocity ($x_1$ [m/s]), shot sleeve molten aluminum wave front crest height ($x_2$ [mm]), rod-end backpressure ($x_3$ [bar]), and accumulator intensification pressure ($x_4$ [bar]).
   - Wave dynamics: Closed-loop wave-break prevention profile during slow shot phase ($< 0.5$ m/s) to prevent air entrapment.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with ultra-fast proportional servovalve slew rate limiting (transition from slow shot to fast shot in $< 15$ ms at up to 10 m/s).
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 optical laser scale position encoders on shot rod, 3 piezoresistive pressure transmitters on head chamber (up to 400 bar), and 3 cavity vacuum pressure transmitters.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Die Close/Lockup (45,000 kN toggle), Ladle Pouring, Slow Shot Wave-Free Fill, Cavity Vacuum Draw, Fast Shot Velocity Rise, Die Cavity Impact / Deceleration, Hydraulic Intensification Squeeze (350 bar hold), Biscuit Solidification Timer, Die Open Breakaway, Core Pull Sequencing, Part Ejector Forward, and Die Spray/Blow Lubrication.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on injection velocity overshoot, biscuit thickness variance, cavity vacuum loss, and toggle lockup tonnage deviation. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Mechanical_DieCastingCell_RealTimeShotInjectionControl`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `."""

st_code = generate_gigacasting_st.generate_hpdc_code()
assistant_content = f"```iec-st\n{st_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

agent_id = uuid.uuid4().hex[:8]
output_path = Path(f"data/swarm_raw/agent_{agent_id}.json")
output_path.parent.mkdir(parents=True, exist_ok=True)

with open(output_path, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"Dataset successfully saved to: {output_path}")
print(f"Assistant Content Character Count: {len(assistant_content):,}")
print(f"ST Block Character Count: {len(st_code):,}")

# Validate using validate_iec.py
cmd = [sys.executable, "validate_iec.py", str(output_path)]
result = subprocess.run(cmd, capture_output=True, text=True)
print("Validation Output:\n", result.stdout)
if result.stderr:
    print("Validation Errors:\n", result.stderr)

if result.returncode != 0:
    print("VALIDATION FAILED!")
    sys.exit(1)
else:
    print("VALIDATION PASSED WITH 0 ERRORS!")
