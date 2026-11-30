# scratch/build_chassis_nutrunner.py
"""
Assembly, Parity Verification & Dataset Generation Script
Target FB: FB_Automotive_Chassis_16SpindleNutrunner_TorqueAngleTightening
Domain: Automotive & Commercial Vehicles (Chassis Assembly & Torque-Angle Fastening)
Target Characters: STRICTLY 250,000 - 450,000 characters
"""

import os
import sys
import json
import uuid
import subprocess

# Ensure project directories on sys.path
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)
if PROJECT_ROOT not in sys.path:
    sys.path.insert(0, PROJECT_ROOT)

from nutrunner_p1_vars import generate_vars
from nutrunner_p2_tmr import generate_tmr
from nutrunner_p3_observer import generate_observer
from nutrunner_p4_mpc import generate_mpc
from nutrunner_p5_fsm import generate_fsm
from nutrunner_p6_alarms import generate_alarms
from nutrunner_p7_safety import generate_safety
from nutrunner_p8_telemetry import generate_telemetry
from validate_iec import check_parity, validate_json_file

def assemble_full_code() -> str:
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
    print("================================================================================")
    print(" ASSEMBLING INDUSTRIAL IEC 61131-3 DATASET (V7 MAX-PERSONA)")
    print(" FB: FB_Automotive_Chassis_16SpindleNutrunner_TorqueAngleTightening")
    print("================================================================================")

    code = assemble_full_code()
    char_count = len(code)
    line_count = len(code.splitlines())
    print(f"Total Assembled Character Count: {char_count:,} characters")
    print(f"Total Lines: {line_count:,} lines")

    # Gate check against [250,000, 450,000]
    if char_count < 250000:
        print(f"CRITICAL ERROR: Character count {char_count:,} is below 250,000 threshold!")
        sys.exit(1)
    elif char_count > 450000:
        print(f"CRITICAL ERROR: Character count {char_count:,} exceeds 450,000 threshold!")
        sys.exit(1)
    else:
        print(f"SUCCESS: Character count {char_count:,} is strictly within [250,000, 450,000]!")

    # Verify parity
    parity_result = check_parity(code, min_chars=250000, max_chars=450000)
    print("\nParity Check Result:")
    print("Verdict:", parity_result["verdict"])
    print("Counts:", parity_result["counts"])
    if parity_result["errors"]:
        print("ERRORS:")
        for e in parity_result["errors"]:
            print(" -", e)
        sys.exit(1)
    if parity_result["warnings"]:
        print("WARNINGS:")
        for w in parity_result["warnings"]:
            print(" -", w)

    # Prompt record
    user_prompt = """# MISSION: GENERATE MASSIVE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Automotive & Commercial Vehicles (Chassis Assembly & Torque-Angle Fastening)
- **Target System**: Automated Automotive Chassis Multi-Spindle DC Electric Nutrunner & Tightening Station (Vehicle Front/Rear Subframe to Body 16-Spindle Synchronous Bolting, 450 Nm peak torque per spindle) with Dynamic Yield-Point Gradient Observer (dT/d\\theta), Real-Time Piezo Dynamic Bolt Clamping Preload Tension Transducers, Fast Friction Coefficient Windows (mu_thread, mu_underhead), Reaction Bar Pneumatic Clamping & Deflection Strain Gauges, and Class A Safety-Critical VDI/VDE 2862 Category A Fastener Traceability.
- **Target Function Block**: `FB_Automotive_Chassis_16SpindleNutrunner_TorqueAngleTightening`
- **MANDATORY VOLUME**: STRICTLY between **250,000 and 450,000 characters** of compliant IEC 61131-3 Structured Text inside ```iec-st. ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: 250+ strongly typed I/O and internal state variables with bracketed SI units `[Nm]`, `[deg]`, `[rpm]`, `[kN]`, `[rad/s]`, `[bar]`, `[deg C]`, `[ms]`, `[%]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 distinct sensor triads (Spindle Dual Resolver Torque Transducers, Spindle Angle Quadrature Encoders, Dynamic Joint Clamping Force Load Cells, Multi-Spindle Reaction Torque Bar Load Cells, Socket Home Position Inductive Sensors) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]), dynamic Kellermann & Klein bolt tightening physics (F_M = T / [0.159 P + 0.578 d2 mu_th + 0.5 Db mu_b]), yield-point torque-angle gradient transition detector (d2T/dtheta2), multi-spindle cross-talk elastic relaxation interaction matrix ([C] 16x16), and socket slip friction compensation.
4. **Phase 3: Receding-Horizon MPC Optimization**: Horizon N=8 unrolled forward trajectories, quadratic weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with brushless DC servo motor current and spindle angular acceleration limiting.
5. **Phase 4: 16-Stage Deterministic PackML FSM**: Full state machine (Skid Infeed Conveyor Locate, Subframe Hydraulic Lift & Pin Lock, Nutrunner Gantry Z-Axis Approach 120 mm, Socket Cross-Thread Auto-Reverse Align, Snug Torque Fast Run-Down 350 rpm to 35 Nm, Synchronous Cross-Pattern 16-Spindle Elastic Tightening, Yield-Point Angle Measurement Phase, Elastic Relaxation Dwell Compensation, Over-Angle Quality Verification, Tool Retraction Safe Clearance, Subframe Lower & Release, Skid Outfeed Handshake, Emergency Safe Spindle Kill PL e Trip).
6. **Phase 5: ANSI/ISA-18.2 Process Alarms**: Multi-tiered HH, H, L, LL alarms with deadband hysteresis on final torque, angle overrun, stripped thread detect, bolt yield failure, inverter overtemp, gantry positioning error.
7. **Phase 6: ISO 13849-1 Category 4 PL e Safety Interlocks**: Dual-channel reaction bar safety switches, light curtains with muting, operator emergency stop dual contactors, anti-pinch gantry pressure edge sensors.
8. **Phase 7: 32-Bit Bit-Packed Telemetry & Real-Time SPC**: Telemetry registers (dwStatusWord1..4, dwAlarmWord1..8) and real-time Cpk statistical capability indices across torque, angle, and clamp load."""

    formatted_assistant_content = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": formatted_assistant_content}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"agent_{agent_id}.json"
    output_path = os.path.join(PROJECT_ROOT, "data", "swarm_raw", output_filename)

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSaved dataset record to: {output_path}")

    # Validate with validate_iec.py CLI tool
    cmd = [
        sys.executable,
        os.path.join(PROJECT_ROOT, "validate_iec.py"),
        output_path,
        "--min-chars", "250000",
        "--max-chars", "450000"
    ]
    print(f"Executing CLI verification: {' '.join(cmd)}")
    proc = subprocess.run(cmd, capture_output=True, text=True)
    print("\n--- CLI Output ---")
    print(proc.stdout)
    if proc.stderr:
        print("--- CLI Errors ---")
        print(proc.stderr)

    if proc.returncode != 0:
        print(f"FAILED: CLI validation failed with returncode {proc.returncode}")
        sys.exit(1)
    else:
        print(f"*** COMPLETE SUCCESS: {output_filename} passed validation with 0 errors! ***")
        print(f"Final Character Count: {char_count:,} characters")
        print(f"Estimated Token Count: {char_count // 4:,} tokens")

if __name__ == "__main__":
    main()
