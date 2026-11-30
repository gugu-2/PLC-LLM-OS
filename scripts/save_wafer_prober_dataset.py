#!/usr/bin/env python3
"""
scripts/save_wafer_prober_dataset.py
Saves the completed dataset to data/swarm_raw/agent_<uuid>.json and validates with validate_iec.py
"""

import os
import sys
import json
import uuid
import subprocess

# Add project root to sys.path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))
from scripts.build_wafer_prober_full import generate_wafer_prober_st
from validate_iec import validate_json_file, check_parity

user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Electronics & Semiconductor Manufacturing (Wafer Sort & Automatic Test Equipment - ATE)
- Target System: 300mm Automated Silicon Wafer Prober with Sub-Micron Direct-Drive Air-Bearing Stage, Dynamic Multi-Zone Stirling/Chiller Thermal Chuck (-40 deg C to +150 deg C), and Multi-Contact Scrub Force Feedback Control.
- Target Function Block Name: FB_Semiconductor_WaferProber_PrecisionThermalChuck

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Chuck center zone temperature deviation ($x_1$ [deg C]), chuck edge perimeter zone temperature deviation ($x_2$ [deg C]), probe card Z-axis vertical contact overdrive force ($x_3$ [N]), and probe tip lateral scrub displacement ($x_4$ [um]).
   - Multi-zone thermal & mechanical contact physics: Radial thermal conductivity coupling between center and edge zones, thermo-elastic chuck expansion ($Z_{drift} = \alpha \cdot L \cdot \Delta T$), and cantilever probe pin contact scrub elastoplasticity.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with thermoelectric Peltier / resistive heater power and chiller refrigerant bypass valve slew rate limiting.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 center-zone embedded Pt100 RTDs, 3 edge-zone embedded Pt100 RTDs, and 3 piezo force load cells on the Z-stage platen.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Stage Homing / Reference Calibration, Thermal Chuck Pre-Conditioning (Temp Soak to Target e.g. -40 C or +125 C), Chuck Flatness Laser Mapping, Wafer Robotic Load & Vacuum Lock, Optical Pattern Recognition Die Alignment, Die Stepping Indexing (XYZ Theta), Probe Card Touchdown Detection, Overdrive Scrub Force Application (50 um scrub), ATE Test Execution Handshake, Touchdown Z-Retract, Multi-Die Stepping Loop, Wafer Vacuum Release, and Thermal Condensation Prevention Nitrogen Purge Abort.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on chuck temperature overshoot, thermal gradient unbalance (Center vs Edge > 0.5 C), contact force overload, vacuum leakage, and dew point condensation risk. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Semiconductor_WaferProber_PrecisionThermalChuck`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `."""

def save_dataset():
    st_code = generate_wafer_prober_st()
    assistant_content = f"```iec-st\n{st_code}\n```"
    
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
        json.dump(record, f, indent=2, ensure_ascii=False)
        
    print(f"Saved dataset to {filename}")
    print(f"Assistant content length: {len(assistant_content):,} characters")
    print(f"Raw Structured Text length: {len(st_code):,} characters")
    
    # Run validation
    errs = validate_json_file(filename)
    if errs:
        print(f"VALIDATION FAILED with {len(errs)} errors:")
        for e in errs:
            print(f"  - {e}")
        return None, errs
    else:
        print("VALIDATION SUCCESS: 0 errors detected by validate_iec.py")
        parity_res = check_parity(st_code)
        print("Parity Audit Summary:")
        print(f"  Verdict: {parity_res['verdict']}")
        print(f"  Counts: {parity_res['counts']}")
        return filename, []

if __name__ == "__main__":
    fn, errs = save_dataset()
    if errs:
        sys.exit(1)
    else:
        print("Dataset successfully created and validated.")
