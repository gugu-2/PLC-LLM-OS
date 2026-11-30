#!/usr/bin/env python3
"""
scratch/build_can_seamer.py
Assembles all modules of FB_FoodBev_RotaryCanSeamer_60kCPH_DoubleSeamProfile,
verifies exact parity, validates with validate_iec.py, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch/canseamer to sys.path
sys.path.insert(0, str(Path(__file__).parent / "canseamer"))

from canseamer_p1_vars import generate_header_and_vars
from canseamer_p1b_init import generate_cold_start_init
from canseamer_p2_tmr import generate_phase1_tmr
from canseamer_p3_observer import generate_phase2_observer
from canseamer_p4_mpc import generate_phase3_mpc
from canseamer_p5_fsm import generate_phase4_packml
from canseamer_p6_alarms import generate_phase5_alarms
from canseamer_p7_safety import generate_phase6_safety
from canseamer_p8_telemetry import generate_phase7_telemetry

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
    
    print("=" * 60)
    print("ASSEMBLED FUNCTION BLOCK STATISTICS:")
    print(f"Character Count : {char_count:,} characters")
    print(f"Line Count      : {line_count:,} lines")
    print("=" * 60)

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
    temp_st_path = Path("scratch/test_can_seamer.st")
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
    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial high-speed food and beverage manufacturing.

Target System:
- Domain: Food & Beverage Processing
- System: 60,000 Cans/Hour Continuous Rotary High-Speed Beverage Double-Seam Can Seamer (12 seaming stations on rotating carousel) with Electronic Cam Infeed, Dual-Stage Seaming Roll Profile Force Feedback (1st operation curl roll, 2nd operation flattening roll), Real-Time Multi-Axis Piezoelectric Seaming Force Load Cells (0..8 kN), Inert Liquid Nitrogen Dosing Pre-Seam Verification, Cover Feed Separator Timing, and Coaxial Vision Seam Thickness & Overlap Inspection (Cpk >= 1.67).
- Function Block: `FB_FoodBev_RotaryCanSeamer_60kCPH_DoubleSeamProfile`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. To reach 250k-450k characters without truncation or token exhaustion, write modular Python phase generators in `scratch/`:
   - `scratch/canseamer_p1_vars.py`: Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units `[N]`, `[kN]`, `[mm]`, `[um]`, `[deg]`, `[rpm]`, `[bar]`, `[ms]`, `[%]`, etc.
   - `scratch/canseamer_p2_tmr.py`: Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Carousel Master Resolver, 1st Operation Roll Force, 2nd Operation Roll Force, Nitrogen Dosing Pressure, Can Infeed Optical Gate) with discrepancy timers and bumpless degradation.
   - `scratch/canseamer_p3_observer.py`: First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), double-seam metal plasticity deformation equations, can end curl radius calculation, hook overlap depth estimate, and carousel centrifugal force compensation.
   - `scratch/canseamer_p4_mpc.py`: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with electronic cam servo position and roll force clamping.
   - `scratch/canseamer_p5_fsm.py`: 16-stage deterministic PackML production state machine (Infeed Pacing, Can Body Lift, Cover Feed Separation, Nitrogen Dosing Pulse, 1st Operation Roll Engagement, Intermediate Overlap Check, 2nd Operation Roll Tightening, Seam Ironing, Discharge Pusher Handshake, Continuous 60k CPH High-Speed Mode, Jam Clearance, CIP Sanitization Washdown, etc.).
   - `scratch/canseamer_p6_alarms.py`: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on roll force overload, seam thickness deviation, cover miss detect, nitrogen under-dosing, carousel bearing vibration.
   - `scratch/canseamer_p7_safety.py`: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: dual-channel safety enclosure guard interlocks, infeed pinch point light curtains, rotary torque slip clutch sensor, rapid pneumatic brake stop (< 50 ms).
   - `scratch/canseamer_p8_telemetry.py`: 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics.
3. Write an assembly script `scratch/build_can_seamer.py` that executes the phases, validates the assembled code with `python validate_iec.py <output_file> --min-chars 200000`, verifies character count >= 250,000, and saves to `data/swarm_raw/agent_<uuid>.json`.
4. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK.
5. Once saved and validated with PASS, report completion with exact character and token count."""

    assistant_content = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    json_path = Path(f"data/swarm_raw/agent_{agent_id}.json")

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSaved dataset to {json_path}")
    print(f"File Size: {os.path.getsize(json_path):,} bytes")

    # Validate the generated JSON file with validate_iec.py
    print(f"\nRunning validate_iec.py on {json_path}...")
    json_val_result = subprocess.run([sys.executable, "validate_iec.py", str(json_path), "--min-chars", "200000"], capture_output=True, text=True)
    print("JSON Validator stdout:\n", json_val_result.stdout)
    if json_val_result.stderr:
        print("JSON Validator stderr:\n", json_val_result.stderr)

    if json_val_result.returncode != 0:
        print("ERROR: JSON validation failed!")
        sys.exit(json_val_result.returncode)

    print("ALL VALIDATION CHECKS PASSED PERFECTLY!")
    print(f"AGENT ID: {agent_id}")
    print(f"RAW ST CHARS: {char_count:,}")
    print(f"TOKEN COUNT ESTIMATE (~char/4): ~{char_count // 4:,} tokens")

if __name__ == "__main__":
    main()
