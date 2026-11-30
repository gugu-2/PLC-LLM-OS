#!/usr/bin/env python3
"""
scripts/save_conformal_coating_dataset.py
Saves the FB_Electronics_SMT_ConformalCoating_SelectiveJetDispenser dataset to data/swarm_raw/
and runs validation.
"""

import sys
import os
import json
import uuid
from pathlib import Path

# Add project root to sys.path
root_dir = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(root_dir))

from scripts.build_conformal_coating_full import generate_conformal_coating_st
from validate_iec import validate_json_file, check_parity

USER_PROMPT = r"""You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Electronics & SMT Manufacturing (Automotive & Aerospace PCB Reliability Packaging)
- Target System: High-Speed Automotive PCB Conformal Coating Machine with Dual-Lane Conveyor Pacing, Piezoelectric Selective Jetting Micro-Valve (300 drops/sec), Ultrasonic Coating Film Thickness Gauge, and Inline UV Fluorescence Vision Inspection.
- Target Function Block Name: FB_Electronics_SMT_ConformalCoating_SelectiveJetDispenser

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Fluid nozzle manifold pressure ($x_1$ [bar]), dispensed micro-droplet volume ($x_2$ [nL]), nozzle temperature-dependent fluid viscosity ($x_3$ [mPa*s]), and wet film thickness ($x_4$ [um]).
   - Rheology & fluid velocity coupling: Temperature-dependent viscosity compensation ($\mu(T) = \mu_0 \cdot \exp(b/T)$), corner velocity feedforward volumetric coupling ($Q = W \cdot H \cdot V_{tcp}$), and droplet break-off capillary pinch-off dynamics.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with piezo valve pulse open duration and fluid pressure slew rate limiting.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 piezoresistive fluid delivery pressure transmitters, 3 non-contact ultrasonic film thickness gauges, and 3 inline UV fluorescence photodiode sensors.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Dual-Lane PCB Infeed Pacing, SMEMA Interlock Handshake, Clamping / Board Edge Clamping, 2D Barcode Read & Recipe Fetch, Fiducial Optical Alignment, Needle / Nozzle Calibration Purge, Gravimetric Micro-Balance Tare Calibration, Selective Jet Coating Dispensing Run, Corner Deceleration Volumetric Compensation, Ultrasonic Wet Film Thickness Gauge Scan, Inline UV LED Curing & AOI Inspection, Solvent Needle Wiper Clean, Unclamp & Outfeed Transfer, and Keep-Out Zone (KOZ) Dispense Abort.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on fluid pressure, nozzle temperature, coating thickness, Keep-Out Zone breach, and exhaust airflow. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Electronics_SMT_ConformalCoating_SelectiveJetDispenser`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `."""

def main():
    st_code = generate_conformal_coating_st()
    char_len = len(st_code)
    print(f"Generated ST code length: {char_len:,} characters.")

    # Validate raw code first
    parity_res = check_parity(st_code)
    print("Raw ST Parity Verdict:", parity_res["verdict"])
    if parity_res["errors"]:
        print("Parity Errors:", parity_res["errors"])
        sys.exit(1)

    # Format JSON structure
    assistant_content = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    # Generate isolated filename
    file_id = uuid.uuid4().hex[:8]
    output_path = Path("data/swarm_raw") / f"agent_{file_id}.json"
    output_path.parent.mkdir(parents=True, exist_ok=True)

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset record to {output_path}")

    # Validate saved JSON file
    errors = validate_json_file(output_path)
    if errors:
        print(f"Validation FAILED with {len(errors)} errors:")
        for e in errors:
            print(" -", e)
        sys.exit(1)
    else:
        print("Validation PASSED: 0 errors!")
        print(f"Counts: {parity_res['counts']}")
        return str(output_path), char_len, file_id

if __name__ == "__main__":
    main()
