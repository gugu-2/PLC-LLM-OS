#!/usr/bin/env python3
"""
save_ev_battery_laser_weld.py
Builds, validates, and saves the FB_Automotive_EV_BatteryModule_LaserBusbarWeldSeamTracking dataset.
"""

import sys
import os
import json
import uuid
from pathlib import Path

# Add project root to sys.path
sys.path.insert(0, str(Path(__file__).parent.parent))
from scripts.build_full_ev_battery_laser_weld import assemble_full_function_block
from validate_iec import check_parity, validate_json_file

user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Automotive & Commercial Vehicles (EV Battery Pack & Module Manufacturing)
- Target System: High-Speed Automated EV Battery Module (Prismatic & Pouch Cell Arrays) Multi-Axis Galvanometer Scanner Fiber Laser Wobble Welding (6 kW, 1070 nm) with Real-Time Optical Triangulation Seam Tracking, Inline Plasma Plume Emission Spectrometry, and Inert Shielding Gas Mass Flow Control.
- Target Function Block Name: FB_Automotive_EV_BatteryModule_LaserBusbarWeldSeamTracking

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Seam tracking lateral trajectory error ($x_1$ [um]), weld penetration depth ($x_2$ [um]), plasma plume emission intensity ($x_3$ [mV]), and shielding gas laminar boundary layer flow velocity ($x_4$ [m/s]).
   - Laser keyhole dynamics: Rossoni-Steen keyhole drilling threshold, circular/figure-8 wobble oscillation frequency ($f_w = 400$ Hz, $A_w = 1.2$ mm), and plasma photodiode spectral ratio ($I_{plasma} / I_{thermal}$).
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with modulated laser power (0 to 6,000 W) and galvo mirrors speed slew rate limiting.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 optical seam tracking laser triangulation sensors, 3 inline coaxial photodiode plasma sensors, and 3 thermal IR pyrometers.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Module Fixture Pneumatic Clamping (25 kN hold), 3D Laser Profile Surface Scanning, Seam Gap Dimension Verification, Shielding Gas Pre-Purge (Argon 25 l/min), Laser Enable Pilot Aiming, Dynamic Wobble Welding Pass, On-the-Fly Galvo Tracking Interpolation, Post-Weld Shielding Gas Quench, Optical Triangulation Bead Metrology (Height, Width, Undercut), 4-Point Kelvin Micro-Ohmic Resistance Check (< 1.5 uOhm per joint), Module Unclamp, and Emergency Beam Dump Fault Lockout.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on laser back-reflection (protective optic damage prevention), seam offset error, plume intensity spatter, shielding gas loss, and chiller cooling loop temp. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Automotive_EV_BatteryModule_LaserBusbarWeldSeamTracking`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `."""

def main():
    print("Assembling FB_Automotive_EV_BatteryModule_LaserBusbarWeldSeamTracking...")
    st_code = assemble_full_function_block().strip()
    assistant_content = f"```iec-st\n{st_code}\n```"

    print(f"ST Code Character Count: {len(st_code):,} characters")
    print(f"Assistant Content Character Count: {len(assistant_content):,} characters")

    # Run check_parity
    parity_result = check_parity(st_code, min_chars=50000)
    print("Parity Verdict:", parity_result["verdict"])
    if parity_result["errors"]:
        print("Parity Errors:", parity_result["errors"])
        sys.exit(1)
    print("Parity Counts:", parity_result["counts"])

    # Prepare JSON dataset record
    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    # Save to data/swarm_raw/agent_<uuid>.json
    uid = uuid.uuid4().hex[:8]
    output_path = Path("data/swarm_raw") / f"agent_{uid}.json"
    output_path.parent.mkdir(parents=True, exist_ok=True)

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Successfully saved to {output_path}")

    # Validate the written JSON file with validate_iec
    json_errors = validate_json_file(output_path, min_chars=50000)
    if json_errors:
        print("JSON Validation FAILED with errors:", json_errors)
        sys.exit(1)
    else:
        print(f"JSON Validation PASSED PERFECTLY with 0 errors on {output_path}!")

    return str(output_path), len(assistant_content), parity_result["counts"]

if __name__ == "__main__":
    main()
