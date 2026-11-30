#!/usr/bin/env python3
"""
scratch/build_blow_molding.py
Assembles all modules of FB_Plastics_BlowMolding_128PointParisonWDS_FuelTank,
verifies exact parity, validates with validate_iec.py, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch/blowmold to sys.path
sys.path.insert(0, str(Path(__file__).parent / "blowmold"))

from blowmold_p1_vars import generate_header_and_vars
from blowmold_p1b_init import generate_cold_start_init
from blowmold_p2_tmr import generate_phase1_tmr
from blowmold_p3_observer import generate_phase2_observer
from blowmold_p4_mpc import generate_phase3_mpc
from blowmold_p5_fsm import generate_phase4_packml
from blowmold_p6_alarms import generate_phase5_alarms
from blowmold_p7_safety import generate_phase6_safety
from blowmold_p8_telemetry import generate_phase7_telemetry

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
    temp_st_path = Path("scratch/test_blow_molding.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(code)

    print(f"\nRunning validate_iec.py on {temp_st_path}...")
    result = subprocess.run([sys.executable, "validate_iec.py", str(temp_st_path), "--min-chars", "200000"], capture_output=True, text=True)
    print("Validator stdout:\n", result.stdout)
    if result.stderr:
        print("Validator stderr:\n", result.stderr)

    if result.returncode != 0:
        print("ERROR: Parity validation on raw ST failed!")
        sys.exit(result.returncode)

    print("SUCCESS: Parity and syntax checks on raw ST passed with 0 errors!")

    # Format JSON dataset record
    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial plastics blow molding manufacturing.

Target System:
- Domain: Plastics & Polymer Processing
- System: Continuous High-Output Multi-Cavity Parison Extrusion Blow Molding Machine (Automotive Multi-Layer HDPE Fuel Tanks & Technical Industrial Containers, 50-liter capacity) with 128-Point Dynamic Parison Wall Thickness Radial Servo Slit Regulation (WDS/PWDS), Multi-Layer Co-Extrusion Barrier Layer (HDPE / EVOH / Regrind / Adhesive / HDPE), In-Mold High-Pressure Needle Blow (12 bar) with Internal Cryogenic Nitrogen Cooling, Parison Sag Length Optical Infrared Laser Gate, and Automated Robot Part De-Flashing Trimmer.
- Function Block: `FB_Plastics_BlowMolding_128PointParisonWDS_FuelTank`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. To reach 250k-450k characters without truncation or token exhaustion, write modular Python phase generators in `scratch/`:
   - `scratch/blowmold_p1_vars.py`: Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units `[bar]`, `[mm]`, `[um]`, `[kN]`, `[deg C]`, `[rpm]`, `[kg/h]`, `[ms]`, `[%]`, etc.
   - `scratch/blowmold_p2_tmr.py`: Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Parison Die Head Melt Pressure, Blow Pin Needle Cavity Pressure, Mold Clamping Toggle Tonnage Strain, Mold Water Cooling Differential Temp, Parison Optical Laser Curtain Height) with discrepancy timers and bumpless degradation.
   - `scratch/blowmold_p3_observer.py`: First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), non-linear viscoelastic polymer parison sag and swell dynamics (K-BKZ integral constitutive model), 128-point parison wall profile interpolation spline, internal cooling heat extraction differential equation, and mold pinch-off weld line integrity model.
   - `scratch/blowmold_p4_mpc.py`: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with radial servo slit gap actuator voltage and hydraulic blow air pressure clamping.
   - `scratch/blowmold_p5_fsm.py`: 16-stage deterministic PackML production state machine (Extruder Co-Extrusion Sync, 128-Point Parison Profile Interpolation Program, Optical Sag Gate Detection, Mold Fast Close & Low Pressure Interlock, High-Tonnage Lockup 2000 kN, Calibrated Blow Needle Incursion, High-Pressure 12 bar Expansion Blow, Cryogenic Internal Gas Circulation Cooling, Exhaust Pressure Venting, Mold Proportional Deceleration Open, Robot Part Extraction & Flash Trimming Handshake, Scrap Conveyor Regrind Return, Emergency Safe Mold Open PL e Trip, etc.).
   - `scratch/blowmold_p6_alarms.py`: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on parison blow pressure failure, die melt overpressure (> 320 bar), pinch-off temperature deviation, wall thickness minimum breach, cycle time drift, hydraulic oil overtemp.
   - `scratch/blowmold_p7_safety.py`: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: dual-channel safety gate interlock monitoring (< 30 ms), mechanical anti-drop ratchet pawl lock, blow pin pinch safety light curtain, emergency pneumatic pressure dump valve.
   - `scratch/blowmold_p8_telemetry.py`: 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics across wall thickness and container volume.
3. Write an assembly script `scratch/build_blow_molding.py` that executes the phases, validates the assembled code with `python validate_iec.py <output_file> --min-chars 200000`, verifies character count >= 250,000, and saves to `data/swarm_raw/agent_<uuid>.json`.
4. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK.
5. Once saved and validated with PASS, report completion with exact character and token count."""

    fenced_code = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": fenced_code}
        ]
    }

    # Generate unique output file
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSaved synthetic dataset to: {output_filename}")
    file_size_bytes = os.path.getsize(output_filename)
    print(f"File Size on Disk: {file_size_bytes:,} bytes")

    # Validate generated JSON file with validate_iec.py
    print(f"\nRunning validate_iec.py on {output_filename}...")
    json_val_result = subprocess.run([sys.executable, "validate_iec.py", output_filename, "--min-chars", "200000"], capture_output=True, text=True)
    print("JSON Validator stdout:\n", json_val_result.stdout)
    if json_val_result.stderr:
        print("JSON Validator stderr:\n", json_val_result.stderr)

    if json_val_result.returncode != 0:
        print("ERROR: JSON dataset validation failed!")
        sys.exit(json_val_result.returncode)

    print("=" * 70)
    print("ALL VERIFICATIONS COMPLETED SUCCESSFULLY!")
    print(f"Agent ID        : agent_{agent_id}")
    print(f"JSON Target     : {output_filename}")
    print(f"Character Count : {char_count:,} characters")
    print(f"Line Count      : {line_count:,} lines")
    print(f"File Size       : {file_size_bytes:,} bytes")
    print("Verdict         : PASS (0 errors)")
    print("=" * 70)

if __name__ == "__main__":
    main()
