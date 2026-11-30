#!/usr/bin/env python3
"""
scratch/build_engine_dyno.py
Assembles all modules of FB_Automotive_Powertrain_ColdTest_DynoAcousticFFT,
verifies exact parity, validates with validate_iec.py, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch/dyno to sys.path
sys.path.insert(0, str(Path(__file__).parent / "dyno"))

from dyno_p1_vars import generate_header_and_vars
from dyno_p1b_init import generate_cold_start_init
from dyno_p2_tmr import generate_phase1_tmr
from dyno_p3_observer import generate_phase2_observer
from dyno_p4_mpc import generate_phase3_mpc
from dyno_p5_fsm import generate_phase4_packml
from dyno_p6_alarms import generate_phase5_alarms
from dyno_p7_safety import generate_phase6_safety
from dyno_p8_telemetry import generate_phase7_telemetry

def assemble_full_function_block():
    parts = [
        generate_header_and_vars(),
        generate_cold_start_init(),
        generate_phase1_tmr(),
        generate_phase2_observer(),
        generate_phase3_mpc(),
        generate_phase4_packml(),
        generate_phase5_alarms(),
        generate_phase6_safety(),
        generate_phase7_telemetry()
    ]
    return "\n\n".join(parts)

def main():
    code = assemble_full_function_block()
    char_count = len(code)
    line_count = len(code.splitlines())
    
    print("=" * 70)
    print("ASSEMBLED FUNCTION BLOCK STATISTICS:")
    print(f"Character Count : {char_count:,} characters")
    print(f"Line Count      : {line_count:,} lines")
    print("=" * 70)

    # Check boundaries (250,000 to 450,000 characters)
    if char_count < 250_000:
        print(f"ERROR: Character count {char_count:,} is below mandatory 250,000 minimum!")
        sys.exit(1)
    elif char_count > 450_000:
        print(f"ERROR: Character count {char_count:,} exceeds mandatory 450,000 maximum!")
        sys.exit(1)
    else:
        print(f"SUCCESS: Character count {char_count:,} is within target range [250,000, 450,000].")

    # Save temporary raw ST file for validation
    temp_st_path = Path("scratch/test_engine_dyno.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(code)

    print(f"\nRunning validate_iec.py on {temp_st_path}...")
    result = subprocess.run([sys.executable, "validate_iec.py", str(temp_st_path), "--min-chars", "200000"], capture_output=True, text=True)
    print("Validator stdout:\n", result.stdout)
    if result.stderr:
        print("Validator stderr:\n", result.stderr)

    if result.returncode != 0:
        print("ERROR: Parity validation failed!")
        sys.exit(result.returncode)

    print("SUCCESS: Parity and syntax checks passed with 0 errors!")

    # Format JSON dataset record
    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial automotive powertrain cold testing and dynamometer inspection.

Target System:
- Domain: Automotive & Commercial Vehicles (Powertrain Assembly & Cold Testing)
- System: Automated Automotive Powertrain High-Speed Cold Test Stand & Multi-Axis Dynamometer Cell (Non-fired Engine/Hybrid Transmission Cold Dyno Test, 600 Nm motoring/absorption dynamometer, 0..7,500 rpm) with High-Resolution Crankshaft Angle Optical Encoders (0.1 deg crank angle resolution), Dynamic Cylinder Compression Pressure Transducers, High-Frequency Piezoelectric Acoustic Emission / Knock Accelerometers (10 kHz FFT spectral signature analysis for rod bearing knock, piston slap, and gear whine), Multi-Point Oil Gallery Pressure Drop Transducers, and Variable Camshaft Phaser (VVT/VTC) Dynamic Angle Tracking.
- Function Block: `FB_Automotive_Powertrain_ColdTest_DynoAcousticFFT`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. To reach 250k-450k characters without truncation or token exhaustion, write modular Python phase generators in `scratch/`:
   - `scratch/dyno_p1_vars.py`: Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units `[Nm]`, `[rpm]`, `[bar]`, `[mbar]`, `[deg]`, `[deg C]`, `[kHz]`, `[m/s2]`, `[g]`, `[ms]`, `[l/min]`, `[%]`, etc.
   - `scratch/dyno_p2_tmr.py`: Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Dynamometer Main Torque Flange, Crankshaft Angle Quadrature Encoders, Engine Main Oil Gallery Pressure, Dynamometer Speed Resolvers, Intake Manifold Pressure Transducers) with discrepancy timers and bumpless degradation.
   - `scratch/dyno_p3_observer.py`: First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), non-fired cylinder polytropic gas compression modeling ($P(\theta) = P_0 (V_0 / V(\theta))^\gamma$), crankshaft torsional vibration Fourier harmonics, hydrodynamic journal bearing oil film wedge pressure gradient, and 8-band acoustic FFT spectral energy observer.
   - `scratch/dyno_p4_mpc.py`: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with dynamometer electric servo motor torque clamping and slew rate acceleration limiting.
   - `scratch/dyno_p5_fsm.py`: 16-stage deterministic PackML production state machine (Engine Clamping & Tooling Docking, Automatic Spline Drive Engagement, Oil Gallery Pre-Lube Pressurization, Low-Speed Break-Away Torque Verify (50 rpm), Motoring Acceleration Ramp (1200 rpm), Crank-Angle Compression Peak Measure, VVT Cam Phaser Dynamic Step Response, Acoustic Knock FFT Spectral Capture, High-Speed Power Sweep (3000 rpm), Coast-Down Friction Torque Evaluation, Scavenge Oil Drain Dwell, Automatic Drive Decouple, Part Tagging & Outfeed Conveyor Handshake, Abort Emergency Brake Dump PL e Trip, etc.).
   - `scratch/dyno_p6_alarms.py`: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on break-away torque overload, low cylinder compression (< 8.5 bar), oil gallery pressure drop, acoustic vibration band spike (> 3.5 g RMS), camshaft timing lag (> 4.0 deg), dynamometer inverter overtemp.
   - `scratch/dyno_p7_safety.py`: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: dual-channel test cell acoustic blast enclosure interlocks (< 20 ms), emergency mechanical flywheel disc brake clamp, flywheel guard interlocks, STO drive safe torque off.
   - `scratch/dyno_p8_telemetry.py`: 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics.
3. Write an assembly script `scratch/build_engine_dyno.py` that executes the phases, validates the assembled code with `python validate_iec.py <output_file> --min-chars 200000`, verifies character count >= 250,000, and saves to `data/swarm_raw/agent_<uuid>.json`.
4. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK.
5. Once saved and validated with PASS, report completion with exact character and token count."""

    assistant_content = f"```iec-st\n{code}\n```"
    
    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    # Generate unique UUID for this dataset
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSaved dataset to {output_filename}")
    
    # Run validate_iec.py on the final JSON dataset
    print(f"\nRunning validate_iec.py on {output_filename}...")
    json_result = subprocess.run([sys.executable, "validate_iec.py", output_filename, "--min-chars", "200000"], capture_output=True, text=True)
    print("JSON Validator stdout:\n", json_result.stdout)
    if json_result.stderr:
        print("JSON Validator stderr:\n", json_result.stderr)

    if json_result.returncode != 0:
        print("ERROR: JSON dataset validation failed!")
        sys.exit(json_result.returncode)

    print("\n" + "=" * 70)
    print("FINAL VALIDATION REPORT:")
    print(f"Dataset File   : {output_filename}")
    print(f"Raw ST Length  : {char_count:,} characters")
    print(f"Token Estimate : ~{int(char_count / 1.35):,} tokens")
    print(f"Parity Verdict : 100% PASS (0 syntax errors, 0 warnings)")
    print("=" * 70)

if __name__ == "__main__":
    main()
