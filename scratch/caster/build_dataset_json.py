# scratch/caster/build_dataset_json.py
"""
Builds and validates the finalized JSON dataset file for FB_Steel_ContinuousCaster_HydraulicOscillator.
"""

import os
import sys
import json
import uuid

# Add current workspace directory to sys.path
sys.path.insert(0, os.path.abspath("."))
from validate_iec import check_parity, validate_json_file

def build_dataset():
    st_file = "scratch/caster/FB_Steel_ContinuousCaster_HydraulicOscillator.st"
    with open(st_file, "r", encoding="utf-8") as f:
        st_code = f.read()

    # User prompt
    user_prompt = r"""# MISSION: GENERATE MASSIVE 350,000 - 480,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Mechanical Engineering & Heavy Metallurgy (Continuous Casting & Steel Solidification)
- **Target Asset**: 4-Strand Continuous Steel Billet/Bloom Caster High-Response Hydraulic Mold Oscillator (Non-Sinusoidal Oscillation 50–400 cpm, Stroke 2–12 mm, Negative Strip Time NST 0.08–0.25 s, Dynamic Lead/Lag Angle Compensation) with Dual-Cylinder Dynamic Synchronous Tilt Control (< 0.05 mm tilt), Real-Time Mold Friction Force Observer ($F_{fric} = F_{cyl} - m_{mold} \ddot{z}$), 32-Point Copper Mold Thermocouple Sticker Breakout Detection System (BDDS), Radioactive Co-60 Gamma Mold Meniscus Level Measurement with Servo Tundish Stopper Rod Control, and Multi-Zone Dynamic Secondary Spray Cooling Water Flow Optimization.
- **Target Function Block**: `FB_Steel_ContinuousCaster_HydraulicOscillator`
- **Output Target**: 350,000 to 480,000 characters of pure, unrolled, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments.

## ARCHITECTURAL PHASES REQUIRED:
1. PHASE 1: VAR Declarations with >=350 strongly typed variables, explicit physical engineering units in brackets [bar], [deg C], [mm], [kN], etc.
2. PHASE 2: Multi-channel 2oo3 TMR Sensor Voting with Discrepancy Timers (TON), deviation tracking, and bumpless degradation across 10 triads.
3. PHASE 3: First-Principles Cyber-Physical State-Space Estimation (8x8 Plant Dynamics, x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]), Non-Sinusoidal Wave Synthesis (5-harmonic Fourier expansion with dynamic lead/lag angle), Real-Time Mold Friction Force Observer (F_fric = F_cyl - F_inertia - F_gravity), Harste-Spitzer Slag Lubrication Dynamics, 32-Point Copper Mold Thermocouple Sticker Breakout Detection System (BDDS) with cross-wave inversion, and 2D Inverse Heat Conduction / Shell Solidification.
4. PHASE 4: Receding-Horizon Model Predictive Control (MPC) with Horizon N=8, unrolled forward trajectories, backward adjoint costate recursion (lambda_k), unrolled Projected Gradient Descent (PGD), and actuator slew rate limits.
5. PHASE 5: 17-Stage Deterministic Production PackML Finite State Machine with 12 unrolled continuous casting execution sub-phases.
6. PHASE 6: ANSI/ISA-18.2 Multi-Tier Process Alarms with deadband hysteresis, debounce timers, unacknowledged tracking, first-out latching, and priority escalation.
7. PHASE 7: ISO 13849-1 Category 4 PL e / SIL 3 Safety Instrumented Functions (SIF-01 to SIF-05) with dual-channel cross-monitoring and dynamic pulse testing.
8. PHASE 8: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Status Registers, Online Welford Statistical Process Control (SPC) for Meniscus Level Mean, StdDev, and Cpk, and Strand Solidification OEE Totalizers."""

    assistant_content = f"```iec-st\n{st_code}\n```"

    parity_res = check_parity(st_code, min_chars=350000, max_chars=500000)
    print("ST Parity Check:", parity_res["verdict"])
    if parity_res["errors"]:
        print("ST Parity Errors:", parity_res["errors"])
        return

    uid = uuid.uuid4().hex[:8]
    json_path = f"data/swarm_raw/agent_{uid}.json"

    record = {
        "domain": "heavy_metallurgy",
        "subdomain": "continuous_casting_oscillator",
        "system": "FB_Steel_ContinuousCaster_HydraulicOscillator",
        "char_count": len(st_code),
        "verification": parity_res,
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset JSON: {json_path}")
    print(f"Character Count: {len(st_code):,} chars")
    
    # Validate JSON file
    json_errs = validate_json_file(json_path, min_chars=350000, max_chars=500000)
    if json_errs:
        print("JSON Validation Errors:", json_errs)
    else:
        print("JSON Validation PASSED PERFECTLY with 0 errors!")
    return json_path

if __name__ == "__main__":
    build_dataset()
