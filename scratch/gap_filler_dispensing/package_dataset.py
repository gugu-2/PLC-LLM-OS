"""package_dataset.py — Package and verify FB_Automotive_EV_Battery_CTP_GapFillerDispense_Profilometry into data/swarm_raw/agent_<uuid>.json"""

import json
import re
import uuid
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
import validate_iec

ST_PATH = Path(__file__).parent / "FB_Automotive_EV_Battery_CTP_GapFillerDispense_Profilometry.st"
OUT_DIR = ROOT / "data" / "swarm_raw"

USER_PROMPT = (
    "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of "
    "domain experience in industrial PLC engineering and electric vehicle battery manufacturing dispensing automation.\n\n"
    "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text Function Block "
    "(`FB_Automotive_EV_Battery_CTP_GapFillerDispense_Profilometry`) for an Automotive & EV Battery Tech "
    "Cell-to-Pack (CTP) Automated 2-Part (2K) Thermal Interface Material (TIM) Volumetric Dispensing System:\n"
    "- Electric Servo Dynamic Metering Rods with linear displacement feedback and dynamic volumetric flow rate conversion\n"
    "- First-Principles Non-Newtonian Thixotropic Rheology Observer (Herschel-Bulkley yield-pseudoplastic model, Arrhenius temperature shift factor, dynamic structural breakdown/recovery kinetics, and Rabinowitsch-Mooney shear correction)\n"
    "- Real-Time 3D Laser Triangulation Profilometer Closed-Loop Feedback for continuous bead width, height, cross-sectional area tracking, optical glint rejection, and dropout hold logic\n"
    "- 6-Axis Robot TCP Velocity Synchronized Feedforward Extrusion (Q_ff = v_tcp * A_target) with path curvature cornering deceleration compensation and bead start/stop suck-back / pre-charge anticipation\n"
    "- Material Degassing Buffer Vacuum Chamber Pressure Regulation\n"
    "- 8x8 Discrete Cyber-Physical State-Space Dynamic Matrices (A, B, C, D) and Discrete Luenberger Observer Innovation (L)\n"
    "- Unrolled Receding-Horizon Model Predictive Control (MPC, N=8 Prediction Horizon) with Adjoint Co-State Backpropagation, Projected Gradient Descent (PGD), Exact Quadratic Stage/Terminal Cost Evaluation, and Actuator Slew-Rate Limits\n"
    "- 2oo3 (Two-Out-Of-Three) Triple Modular Redundancy (TMR) Voting across 4 Critical Transducer Triads (Resin Part A Pressure, Hardener Part B Pressure, Mix Head Discharge Pressure, Degas Chamber Vacuum) with Discrepancy Timers and Bumpless Fallback Degradation\n"
    "- OMAC PackML ISA-TR88.00.02 17-State Deterministic Production Finite State Machine (Clearing, Stopped, Starting, Idle, Suspending, Suspended, Unsuspending, Execute, Stopping, Aborting, Aborted, Holding, Held, Unholding, Resetting, Completing, Complete)\n"
    "- ANSI/ISA-18.2 Multi-Tier Process Alarm Management across 12 Critical Process Parameters (HH, H, L, LL with Deadband Hysteresis, Debounce Timers, and Priority Escalation)\n"
    "- ISO 13849-1 Category 4 Performance Level e (Cat 4 PL e) Dual-Channel Safety Instrumented Interlocks (E-Stop, Enclosure Guard Locking, Perimeter Optical Light Curtains, Burst Disc Rupture Detection, and Safe Torque Off STO Actuation)\n"
    "- 32-Bit Bit-Packed Industrial Telemetry Registers (System Status Word, Diagnostic Word, Alarm Trip Word) and Rolling 50-Pack Statistical Process Control (SPC) Quality Capability Engine computing Sample Means, Sample Standard Deviations, and Cp / Cpk Process Capability Indices for Battery Pack Tray Floor Bead Profilometry Quality Gate Certification.\n\n"
    "Ensure 100% IEC 61131-3 syntax parity, bracketed physical units across declarations and comments ([bar], [mL/s], [mm], [mm/s], [deg C], [mbar], [Pa.s], [Pa], [ms], [%], [N]), and complete unrolled mathematical expressions with ZERO placeholders or ellipsis comments."
)

def main():
    if not ST_PATH.exists():
        print(f"Error: {ST_PATH} does not exist. Run assemble.py first.")
        sys.exit(1)

    st_code = ST_PATH.read_text(encoding="utf-8")
    char_count = len(st_code)
    print(f"Loaded ST code: {char_count:,} characters, {len(st_code.splitlines()):,} lines")

    # Validate ST directly
    parity_result = validate_iec.check_parity(st_code, min_chars=350000, max_chars=480000)
    print("Direct ST Parity Check:")
    print(f"  Verdict: {parity_result['verdict']}")
    print(f"  Errors : {parity_result['errors']}")
    print(f"  Counts : {parity_result['counts']}")
    if parity_result["verdict"] != "PASS":
        print("ST parity check failed! Aborting packaging.")
        sys.exit(1)

    # Package into JSON with triple backticks iec-st
    assistant_code = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    out_json = OUT_DIR / f"agent_{agent_id}.json"
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
    print(f"Saved dataset JSON: {out_json} ({out_json.stat().st_size:,} bytes)")

    # Validate JSON with validate_iec
    json_errors = validate_iec.validate_json_file(out_json, min_chars=350000, max_chars=480000)
    print(f"validate_json_file result: {len(json_errors)} errors")
    if json_errors:
        for err in json_errors:
            print(f"  ERROR: {err}")
        sys.exit(1)

    print("\n================================================================================")
    print("SUCCESS: Dataset fully generated, assembled, packaged, and verified!")
    print(f"File: {out_json}")
    print(f"ST Char Count: {char_count:,}")
    print("================================================================================")

if __name__ == "__main__":
    main()
