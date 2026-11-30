#!/usr/bin/env python3
"""
save_agent_json.py
Packages the assembled Structured Text Function Block into the official
dataset JSON format and saves to data/swarm_raw/agent_<uuid>.json.
"""

import os
import sys
import json
import uuid
from pathlib import Path

# Add current dir and project root to path
sys.path.insert(0, str(Path(__file__).parent))
sys.path.insert(0, str(Path(__file__).parent.parent.parent))

from canseamer_assemble import assemble_st
from validate_iec import check_parity, validate_json_file

def main():
    st_code = assemble_st()
    char_count = len(st_code)
    
    # Run parity verification
    parity_result = check_parity(st_code, min_chars=350000, max_chars=500000)
    if parity_result["verdict"] != "PASS":
        print("PARITY CHECK FAILED:")
        for err in parity_result["errors"]:
            print(" -", err)
        sys.exit(1)
        
    print(f"ST Verification Passed: {char_count:,} chars, {parity_result['counts']['IF']} IF/END_IF, {parity_result['counts']['physical_units']} units")

    # Generate unique 8-character hex UUID
    agent_uuid = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_uuid}.json"

    user_prompt = """# MISSION: GENERATE MASSIVE 350,000 - 480,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Commercial Domain**: Food & Beverage Processing (High-Speed Rotary Canning & Hermetic Double Seaming)
- **Target Asset**: 12-Spindle High-Speed Rotary Beverage Can Seamer (90,000 cans/hour, 202/204 end lids) with Dual-Operation Cam-Driven Seaming Levers (1st Operation Roll Flange Curling & 2nd Operation Roll Seam Flattening), Real-Time Rotary Lifter Chuck Piezo Load Cells (Axial Lifter Pin Pre-Load 0.8 kN to 2.5 kN), In-Line Electromagnetic Acoustic Resonance Testing (EMAT) Seam Tightness / Wrinkle Observer, Under-Cover CO2 Gassing (UCG) Inert Shielding, Automatic Lubrication Dosing, and Sub-50ms Jam Clearance Emergency Stop.
- **Target Function Block**: `FB_FoodBev_RotaryCanSeamer_DoubleSeamInspection`
- **Output Target**: 350,000 to 480,000 characters of pure, unrolled, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

## CYBER-PHYSICAL & MATHEMATICAL RIGOR REQUIRED
1. **Header & Declarations (VAR_INPUT, VAR_OUTPUT, VAR_IN_OUT, VAR)**:
   - Minimum 350 strongly typed variables with explicit bracketed engineering units: [kN], [N], [mm], [um], [rpm], [bar], [ms], [deg], [kHz], [%], [l/min], [g], [MPa], [cans/h].
2. **Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation**:
   - 5 Critical Triads: Turret Main Drive Angular Resolvers (3x optical), Lifter Table Axial Load Cells (3x piezo), Under-Cover CO2 Manifold Pressure Transmitters (3x piezoresistive), EMAT Seam Resonance Acoustic Transducers (3x ultrasonic), and Oil Header Main Bearing Lubrication Pressure (3x piezoresistive).
   - Pairwise deviation, dynamic accumulator leak-down timers, isolated fault latches, and 2oo3 -> 1oo2 failover.
3. **Phase 2: First-Principles Cyber-Physical Observer & State-Space Dynamics**:
   - Sheet metal elasto-plastic contact mechanics (Ludwik-Hollomon hardening for Al 5182 / Al 3104 alloys).
   - Hertzian cylindrical contact stresses, contact width, and boundary friction dissipation.
   - Under-Cover CO2 Gassing (UCG) turbulent mixing and headspace air displacement balance.
   - EMAT electromagnetic acoustic resonance wave propagation and wrinkle attenuation model.
   - Unrolled 8x8 State-Space propagation: x_pred[k+1] = A*x[k] + B*u[k].
   - Unrolled 8x8 Output observation: y_est[k] = C*x[k] + D*u[k].
   - Innovation Kalman filter state correction: x_est = x_pred + L*(y_meas - y_est).
   - Real-time kinematic tracking across all 12 rotary seaming spindles.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)**:
   - Unrolled forward state trajectories across 8 stages.
   - Terminal costate boundary condition lambda[8] = P*(x[8] - x_ref).
   - Unrolled backward adjoint costate recursion lambda[k] = Q*(x[k] - x_ref) + A^T*lambda[k+1].
   - Hamiltonian gradient evaluation grad_u[k] = R*(u[k] - u_ref) + B^T*lambda[k+1].
   - Projected Gradient Descent (PGD) update with hard box constraints and dynamic slew rate limiters.
5. **Phase 4: 17-State Deterministic Production PackML Finite State Machine**:
   - Full implementation of ISA-TR88.00.02 states: STOPPED, STARTING, IDLE, SUSPENDING, SUSPENDED, UNSUSPENDING, HOLDING, HELD, UNHOLDING, EXECUTE, COMPLETING, COMPLETE, RESETTING, STOPPING, ABORTING, ABORTED, CLEARING.
   - EXECUTE state unrolled into 12 distinct production sub-phases across each of the 12 spindles.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix**:
   - 18 distinct process alarms with High-High, High, Low, Low-Low thresholds, deadband hysteresis, debounce timers, and priority escalation.
7. **Phase 6: ISO 13849-1 Category 4 PL e / SIL 3 Safety Instrumented Functions**:
   - Dual-channel guard door interlocks, dual-channel E-Stop pushbuttons, safety light curtains, sub-50ms mechanical jam torque limiter clutch detection, and Safe Torque Off (STO) drive interlocks.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry, OEE Totalizers & Real-Time Cpk SPC Metrics**:
   - Status Words 1..4, Alarm Words 1..8, and Spindle Defect Words 1..4 bit-packing.
   - 50-sample rolling circular SPC engine for Double Seam Thickness, Overlap, and EMAT resonance (Mean, Variance, StdDev, Cp, Cpk >= 1.67 certification).
   - Real-time OEE engine and 12-spindle adaptive tool wear offsets."""

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "domain": "food_beverage",
        "subdomain": "can_seaming_hermetic_integrity",
        "system": "FB_FoodBev_RotaryCanSeamer_DoubleSeamInspection",
        "char_count": len(st_code),
        "verification": parity_result,
        "instruction": user_prompt,
        "input": "",
        "output": assistant_content,
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    output_path = Path(output_filename)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, indent=2, ensure_ascii=False)

    print(f"Successfully generated and saved record to: {output_filename}")
    print(f"Record JSON size: {output_path.stat().st_size:,} bytes")
    print(f"Structured Text Char Count: {len(st_code):,} chars")

    # Validate the written JSON file
    errs = validate_json_file(output_path, min_chars=350000, max_chars=500000)
    if errs:
        print("JSON FILE VALIDATION FAILED:")
        for e in errs:
            print(" -", e)
        sys.exit(1)
    else:
        print("JSON FILE VALIDATION PASSED WITH 0 ERRORS!")

if __name__ == "__main__":
    main()
