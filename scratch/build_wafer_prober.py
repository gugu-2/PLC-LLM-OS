# scratch/build_wafer_prober.py
"""
Assembly & Validation Script for 300mm Automated Silicon Wafer Prober
Function Block: FB_Semiconductor_300mmWaferProber_HexapodThermalChuck
"""

import os
import sys
import json
import uuid
import subprocess

# Ensure both current directory and project root are on sys.path
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)
if PROJECT_ROOT not in sys.path:
    sys.path.insert(0, PROJECT_ROOT)

from waferprober_p1_vars import generate_vars
from waferprober_p2_tmr import generate_tmr
from waferprober_p3_observer import generate_observer
from waferprober_p4_mpc import generate_mpc
from waferprober_p5_fsm import generate_fsm
from waferprober_p6_alarms import generate_alarms
from waferprober_p7_safety import generate_safety
from waferprober_p8_telemetry import generate_telemetry

def assemble_full_code():
    parts = [
        generate_vars(),
        generate_tmr(),
        generate_observer(),
        generate_mpc(),
        generate_fsm(),
        generate_alarms(),
        generate_safety(),
        generate_telemetry()
    ]
    return "\n\n".join(parts)

def main():
    print("Assembling FB_Semiconductor_300mmWaferProber_HexapodThermalChuck...")
    code = assemble_full_code()
    char_count = len(code)
    line_count = len(code.splitlines())
    print(f"Total Assembled Character Count: {char_count:,} characters")
    print(f"Total Lines: {line_count:,} lines")

    # Target: 250,000 to 450,000 characters
    if char_count < 250000:
        print(f"WARNING: Character count {char_count:,} is below 250,000 threshold!")
    elif char_count > 450000:
        print(f"WARNING: Character count {char_count:,} exceeds 450,000 threshold!")
    else:
        print(f"SUCCESS: Character count {char_count:,} is strictly within [250,000, 450,000]!")

    # Check parity directly using validate_iec check_parity
    from validate_iec import check_parity
    parity_result = check_parity(code, min_chars=200000, max_chars=500000)
    print("\nParity Check Result:")
    print("Verdict:", parity_result["verdict"])
    print("Counts:", parity_result["counts"])
    if parity_result["errors"]:
        print("ERRORS:")
        for e in parity_result["errors"]:
            print(" -", e)
    if parity_result["warnings"]:
        print("WARNINGS:")
        for w in parity_result["warnings"]:
            print(" -", w)

    if parity_result["verdict"] != "PASS":
        print("\nStopping before JSON generation due to validation failure.")
        sys.exit(1)

    # Prepare JSON Record
    user_prompt = """# MISSION: GENERATE MASSIVE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Electronics & Semiconductor Packaging
- **Target System**: 300mm Automated Silicon Wafer Prober Precision Cryogenic/Thermal Chuck (-40 deg C to +150 deg C) with 6-Axis Hexapod Nano-Positioning Sub-Micron Probe Alignment (+/- 0.2 um repeatability), Dynamic Multi-Axis Contact Force Overdrive Regulation (0.5 N to 50 N), Closed-Loop Peltier/Chiller Thermal Chuck Expansion Feedforward Compensation, Dynamic High-Voltage/High-Current Parametric Leakage Observer, and Machine Vision Wafer Fiducial Theta Alignment.
- **Target Function Block**: `FB_Semiconductor_300mmWaferProber_HexapodThermalChuck`
- **MANDATORY VOLUME**: STRICTLY between **250,000 and 450,000 characters** of compliant IEC 61131-3 Structured Text inside ```iec-st. ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: 250+ strongly typed I/O and internal state variables with bracketed SI units `[um]`, `[nm]`, `[N]`, `[mN]`, `[deg C]`, `[V]`, `[nA]`, `[uA]`, `[mA]`, `[Ohm]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 distinct sensor triads (Hexapod Z Capacitive Sensors, Contact Force Load Cells, Chuck Pt100 RTDs, Vacuum Chuck Level, Chuck Laser Interferometer) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), 300mm wafer thermo-mechanical radial expansion deformation model ($dr = \\alpha(T) \\cdot r \\cdot \\Delta T$), probe needle tip elastic compliance deflection, and contact resistance $R_c$ dynamic estimation.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/actuator weights ($Q, R, P$), backward adjoint costate recursion ($\\lambda_k$), projected gradient descent (PGD) with hexapod piezo leg voltage and thermal chuck Peltier current clamping.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: FOUP Cassette Load, Robot Pre-Align, Vacuum Chuck Lock, Optical Fiducial Theta Alignment, Thermal Chuck Soak Target Temp, Touchdown Detection, Overdrive Force Squeeze 25 um, Parametric ATE Test Handshake, Multi-Die Step and Settle, Edge Die Clearance, Post-Test Needle Scrub Cleaning, Cold/Hot Thermal Transition, Emergency Z-Retract PL e Trip.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on probe over-force (> 50 N), contact resistance jump, vacuum loss, chuck temperature drift (> +/- 0.1 deg C), hexapod tilt tracking error.
7. **Phase 6: Safety SIF ISO 13849-1 Category 4 PL e Interlocks**: Fast Z-retract collision protection (< 5 ms), dual-channel chamber door safety switch, high-voltage test isolation relay, vacuum burst anti-flyoff latch.
8. **Phase 7: 32-Bit Industrial Telemetry & SPC Cpk**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and real-time Cpk statistical process control metrics."""

    assistant_code = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    agent_uuid = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_uuid}.json"
    os.makedirs("data/swarm_raw", exist_ok=True)

    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSaved dataset to {output_filename}")

    # Run full validate_iec.py on the saved JSON file
    cmd = [sys.executable, "validate_iec.py", output_filename, "--min-chars", "250000", "--max-chars", "450000"]
    print(f"Running command: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("\n--- CLI Validation Output ---")
    print(res.stdout)
    if res.stderr:
        print("STDERR:", res.stderr)

    if res.returncode == 0:
        print(f"\n*** COMPLETE SUCCESS: {output_filename} passed validation with 0 errors! ***")
        return output_filename, char_count, True
    else:
        print(f"\n*** VALIDATION FAILED with exit code {res.returncode} ***")
        return output_filename, char_count, False

if __name__ == "__main__":
    main()
