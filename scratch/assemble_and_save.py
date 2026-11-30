# scratch/assemble_and_save.py
import os
import sys
import json
import uuid
import subprocess

from build_plastics_cast_film import get_header, get_var_input, get_var_output, get_var_internal
from gen_phases_0_to_3 import get_phase0, get_phase1, get_phase2, get_phase3
from gen_phases_4_to_6 import get_phase4, get_phase5, get_phase6
from gen_phases_7_to_9 import get_phase7, get_phase8, get_phase9

sections = [
    get_header().strip(),
    get_var_input().strip(),
    get_var_output().strip(),
    get_var_internal().strip(),
    get_phase0().strip(),
    get_phase1().strip(),
    get_phase2().strip(),
    get_phase3().strip(),
    get_phase4().strip(),
    get_phase5().strip(),
    get_phase6().strip(),
    get_phase7().strip(),
    get_phase8().strip(),
    get_phase9().strip()
]

st_code = "\n\n".join(sections)

user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Plastics & Polymers Processing (High-Speed Barrier Film Extrusion)
- Target System: 5-Layer Barrier Cast Film Line with 64-Zone Thermal Expansion Die Bolt Dynamic Caliper Thickness Profile Control.
- Target Function Block Name: FB_Plastics_CastFilm_MultiZoneDieThermalBoltProfile

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Melt curtain edge neck-in distance ($x_1$ [mm]), chill roll pinning air knife pressure ($x_2$ [mbar]), central film thickness deviation ($x_3$ [um]), and die lip average temperature ($x_4$ [deg C]).
   - Spatial Cross-Direction (CD) decoupling matrix mapping 64 thermal bolt heater outputs to film gauge measurement lanes.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with thermal expansion bolt heater power slew rate limiting.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 beta-ray / radiometric thickness scanning gauges, 3 melt pressure transducers at die inlet, and 3 chill roll surface pyrometers.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Die Preheating, Extruder Speed Sync, Chill Roll Threading, Vacuum Box Pinning, Air Knife Engagement, Radiometric Gauge Scanning Calibrate, 64-Zone CD Profile Closed-Loop Enable, Winder Tension Pacing, Roll Turret Changeover, Die Lip Purge Cycle, and Emergency Overpressure Trip.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on thickness tolerance, melt pressure, chill roll coolant temp, bolt heater burnout, and web wander. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Plastics_CastFilm_MultiZoneDieThermalBoltProfile`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `."""

assistant_content = f"```iec-st\n{st_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": user_prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

file_uuid = uuid.uuid4().hex[:8]
output_filename = f"data/swarm_raw/agent_{file_uuid}.json"
os.makedirs("data/swarm_raw", exist_ok=True)

with open(output_filename, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"Successfully generated and saved record to: {output_filename}")
print(f"ST Code Character Count: {len(st_code):,}")
print(f"Assistant Content Character Count: {len(assistant_content):,}")

# Run validate_iec.py
res = subprocess.run([sys.executable, "validate_iec.py", output_filename], capture_output=True, text=True)
print("--- VALIDATOR OUTPUT ---")
print(res.stdout)
if res.stderr:
    print("--- VALIDATOR ERRORS ---")
    print(res.stderr)

if res.returncode == 0:
    print(f"VALIDATION SUCCESS! File is verified with 0 errors: {output_filename}")
else:
    print(f"VALIDATION FAILED with exit code {res.returncode}")
    sys.exit(1)
