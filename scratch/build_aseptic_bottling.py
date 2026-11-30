#!/usr/bin/env python3
"""
scratch/build_aseptic_bottling.py
Assembles all phases of FB_FoodBev_AsepticBottling_54kBPH_MagneticFlowmeterDosing,
validates syntax and parity with validate_iec.py, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch/aseptic to sys.path
sys.path.insert(0, str(Path(__file__).parent / "aseptic"))

from bottling_p1_vars import generate_header_and_vars
from bottling_p1b_init import generate_cold_start_init
from bottling_p2_tmr import generate_phase1_tmr
from bottling_p3_observer import generate_phase2_observer
from bottling_p4_mpc import generate_phase3_mpc
from bottling_p5_fsm import generate_phase4_packml
from bottling_p6_alarms import generate_phase5_alarms
from bottling_p7_safety import generate_phase6_safety
from bottling_p8_telemetry import generate_phase7_telemetry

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

    # Save temporary raw ST file for parity validation
    temp_st_path = Path("scratch/test_bottling.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(code)

    print(f"\nRunning validate_iec.py on {temp_st_path}...")
    result = subprocess.run([sys.executable, "validate_iec.py", str(temp_st_path), "--min-chars", "200000"], capture_output=True, text=True)
    print("Validator stdout:\n", result.stdout)
    if result.stderr:
        print("Validator stderr:\n", result.stderr)

    if result.returncode != 0:
        print("ERROR: Parity validation failed on raw ST file!")
        sys.exit(result.returncode)

    print("SUCCESS: Raw ST parity and syntax checks passed with 0 errors!")

    # Format JSON dataset record
    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial aseptic liquid packaging.

Target System:
- Domain: Food & Beverage Processing
- System: Continuous High-Speed Rotary Aseptic Isolator Liquid Bottling Monoblock (54,000 bottles/hour, Sensitive Dairy & Functional Beverages) with Micro-Perforated Non-Contact Magnetic Inductive Flowmeter Dosing (0..1,000 ml, +/- 0.2 ml accuracy), Vaporized Hydrogen Peroxide (VHP) Bottle/Cap Pre-Sterilization Tunnel, Overpressure Sterile Air HEPA Isolator Class 100 / ISO 5 Cleanroom, and High-Speed Servo Capping Head Magnetic Hysteresis Torque Feedback.
- Function Block: `FB_FoodBev_AsepticBottling_54kBPH_MagneticFlowmeterDosing`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. To reach 250k-450k characters without truncation or token exhaustion, write modular Python phase generators in `scratch/`:
   - `scratch/bottling_p1_vars.py`: Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units `[ml]`, `[ml/s]`, `[bar]`, `[mbar]`, `[deg C]`, `[ppm]`, `[rpm]`, `[Nm]`, `[ms]`, `[Pa]`, etc.
   - `scratch/bottling_p2_tmr.py`: Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Filling Valve Electromagnetic Flowmeter Pulses, Isolator Chamber Overpressure Transducers, VHP Sterilization Gas Concentration Sensors, Sterile Air HEPA Temperature RTDs, Rotary Carousel Master Resolvers) with discrepancy timers and bumpless degradation.
   - `scratch/bottling_p3_observer.py`: First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), liquid hydrodynamic filling jet profile (Bernoulli & Torricelli viscous flow rate), bottle head-space gas displacement, VHP log-6 microbiological spore kill kinetics (Weibull sterilization model), and capping torque magnetic hysteresis slip observer.
   - `scratch/bottling_p4_mpc.py`: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with proportional filling valve piezo stroke clamping and sterile air overpressure blower fan speed trim.
   - `scratch/bottling_p5_fsm.py`: 16-stage deterministic PackML production state machine (Isolator Pre-Conditioning & HEPA Purge, VHP Sterilization Cycle, Sterile Water Air Purge, Liquid Product Sterile Prime, Bottle Infeed Starwheel Pacing, Centered Neck Clamping, Fast Initial Filling Flow 80%, Precision Micro-Dosing Top-Up 20%, Anti-Drip Snifter Valve Shutoff, Cap Feed VHP Rinse, Magnetic Servo Capping Application 2.5 Nm, Cap Torque Inspection Gate, Rejection Starwheel Handshake, High-Speed Continuous 54k BPH Run, CIP/SIP Caustic Sanitization Loop, Isolator Breach Emergency Seal PL e Trip, etc.).
   - `scratch/bottling_p6_alarms.py`: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on filling volume error (> +/- 0.5 ml), isolator sterile overpressure loss (< 25 Pa), VHP residual vapor concentration, product line temperature drop, cap missing/cocked detect, servo capping torque out-of-tolerance.
   - `scratch/aseptic/bottling_p7_safety.py`: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: dual-channel isolator glove-port breach light barriers, emergency sterile barrier dump valves, infeed starwheel jam mechanical torque clutch trip, operator access door magnetic locks.
   - `scratch/aseptic/bottling_p8_telemetry.py`: 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics across filling accuracy and capping torque.
3. Write an assembly script `scratch/build_aseptic_bottling.py` that executes the phases, validates the assembled code with `python validate_iec.py <output_file> --min-chars 200000`, verifies character count >= 250,000, and saves to `data/swarm_raw/agent_<uuid>.json`.
4. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK.
5. Once saved and validated with PASS, report completion with exact character and token count."""

    fenced_code = f"```iec-st\n{code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": fenced_code}
        ]
    }

    # Generate unique output filename
    unique_id = uuid.uuid4().hex[:8]
    output_json_path = Path(f"data/swarm_raw/agent_{unique_id}.json")
    os.makedirs(output_json_path.parent, exist_ok=True)

    with open(output_json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSaved dataset to: {output_json_path}")
    print(f"File size on disk: {output_json_path.stat().st_size:,} bytes")

    # Run validation on the final JSON file
    print(f"\nValidating final JSON file with validate_iec.py...")
    json_result = subprocess.run([sys.executable, "validate_iec.py", str(output_json_path), "--min-chars", "200000"], capture_output=True, text=True)
    print("JSON Validator stdout:\n", json_result.stdout)
    if json_result.stderr:
        print("JSON Validator stderr:\n", json_result.stderr)

    if json_result.returncode != 0:
        print("ERROR: Final JSON dataset validation failed!")
        sys.exit(json_result.returncode)

    print("=" * 70)
    print("ALL VERIFICATIONS COMPLETED SUCCESSFULLY WITH 0 ERRORS!")
    print(f"File: {output_json_path}")
    print(f"Character Count: {char_count:,}")
    print(f"Estimated Tokens: {char_count // 4:,}")
    print("=" * 70)

if __name__ == "__main__":
    main()
