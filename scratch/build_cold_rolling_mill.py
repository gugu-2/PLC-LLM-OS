# scratch/build_cold_rolling_mill.py
"""
Assembly & Validation Script for 4-High Single-Stand Cold Reversing Rolling Mill
Function Block: FB_Steel_ColdReversingMill_4High_HydraulicAGC_TensionReel
"""

import os
import sys
import json
import uuid
import subprocess

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)
if PROJECT_ROOT not in sys.path:
    sys.path.insert(0, PROJECT_ROOT)

from coldmill_p1_vars import generate_vars
from coldmill_p2_tmr import generate_tmr
from coldmill_p3_observer import generate_observer
from coldmill_p4_mpc import generate_mpc
from coldmill_p5_fsm import generate_fsm
from coldmill_p6_alarms import generate_alarms
from coldmill_p7_safety import generate_safety
from coldmill_p8_telemetry import generate_telemetry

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
    print("Assembling FB_Steel_ColdReversingMill_4High_HydraulicAGC_TensionReel...")
    code = assemble_full_code()
    char_count = len(code)
    line_count = len(code.splitlines())
    print(f"Total Assembled Character Count: {char_count:,} characters")
    print(f"Total Lines: {line_count:,} lines")

    # Target: 250,000 to 450,000 characters
    if char_count < 250000:
        print(f"ERROR: Character count {char_count:,} is below 250,000 threshold!")
        sys.exit(1)
    elif char_count > 450000:
        print(f"ERROR: Character count {char_count:,} exceeds 450,000 threshold!")
        sys.exit(1)
    else:
        print(f"SUCCESS: Character count {char_count:,} is strictly within [250,000, 450,000]!")

    # Check parity directly using validate_iec check_parity
    from validate_iec import check_parity
    parity_result = check_parity(code, min_chars=250000, max_chars=450000)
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
- **Domain**: Mechanical Engineering & Heavy Metallurgy (Cold Rolling of Automotive UHSS / AHSS Sheet)
- **Target System**: 4-High Single-Stand Cold Reversing Rolling Mill (Automotive Advanced High-Strength Steel Sheet, 1,400 mm strip width, 1,200 m/min) with Dynamic Entry & Exit Tension Reels (Dynamic Coiler Tension Regulation 150 kN), High-Speed Hydro-Mechanical Screw-Down Automatic Gauge Control (H-AGC, 10 ms cylinder response time, +/- 1.5 um exit thickness accuracy), Dynamic Work Roll Hydraulic Bending (+/- 1,200 kN) and Work Roll CVC Axial Shifting (+/- 100 mm), 64-Zone Coolant Spray Header Dynamic Shape Control, and Dual-Isotope / X-Ray Thickness Gauge Mass Flow Observer.
- **Target Function Block**: `FB_Steel_ColdReversingMill_4High_HydraulicAGC_TensionReel`
- **MANDATORY VOLUME**: STRICTLY between **250,000 and 450,000 characters** of compliant IEC 61131-3 Structured Text inside ```iec-st. ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: 250+ strongly typed I/O and internal state variables with bracketed SI units `[kN]`, `[MN]`, `[MPa]`, `[mm]`, `[um]`, `[m/min]`, `[m/s]`, `[rpm]`, `[bar]`, `[l/min]`, `[deg C]`, `[kW]`, `[ms]`, `[I-unit]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 distinct sensor triads (Stand Rolling Force Load Cells, Entry/Exit Strip Tension Tensiometers, High-Speed Hydraulic Cylinder Position Encoders, Entry/Exit Laser Doppler Velocimeters, Entry/Exit X-Ray Thickness Gauges) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), Bland & Ford cold rolling friction hill and roll bite elastic recovery model, dynamic strip interstand mass-flow continuity equation ($v_{in} h_{in} = v_{out} h_{out}$), work roll thermal crown expansion model, and strip flatness shape stress profile (I-units Legendre polynomial expansion).
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/actuator weights ($Q, R, P$), backward adjoint costate recursion ($\\lambda_k$), projected gradient descent (PGD) with hydraulic screw-down flow, main mill drive speed trim, and coiler tension motor torque clamping.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Mill Zero-Tare Calibration, Entry Coil Payoff Reel Threading, Roll Bite Threading at Creep Speed, Exit Tension Reel Mandrel Wrap & Gripper Lock, Tension Generation Pre-Load 100 kN, Main Acceleration Ramp to 1,200 m/min, Closed-Loop Mass-Flow H-AGC Active, Forward Pass Rolling, Deceleration Ramp Near Tail, Tail Stop & Reversal Setup, Reverse Pass Acceleration, Pass 2 UHSS Reduction, Final Pass Uncoil, Coil Outfeed Car Handshake, Strip Break / Cobble Emergency Roll Open PL e Trip, and 64-zone Coolant Spray Header Dynamic Shape Control.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on rolling force overload (> 25 MN), strip exit thickness error (> +/- 2.5 um), reel tension collapse (< 10 kN), roll bite oil temperature, strip shape flatness error (> 10 I-units), hydraulic servo valve leakage.
7. **Phase 6: Safety SIF ISO 13849-1 Category 4 PL e Interlocks**: Fast hydraulic roll dump (< 25 ms), dual-channel operator safety enclosure interlocks, entry/exit roll bite safety light curtains, mandrel collapse interlocks, high-pressure hydraulic accumulator safety shutoff.
8. **Phase 7: 32-Bit Industrial Telemetry & SPC Cpk**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and real-time Cpk statistical process control metrics across exit strip thickness and strip flatness I-units."""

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
