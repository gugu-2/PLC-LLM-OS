# scratch/aoi/assemble_and_save.py
"""
Master Assembly, Parity Verification, and JSON Packaging Script
for FB_Electronics_SMT_3D_AOI_VisionInspection dataset.
"""

import os
import sys
import json
import uuid
from pathlib import Path

sys.path.insert(0, os.path.abspath("."))

from scratch.aoi.aoi_p1_vars import generate_part1
from scratch.aoi.aoi_p2_tmr import generate_part2
from scratch.aoi.aoi_p3_observer import generate_part3
from scratch.aoi.aoi_p4_mpc import generate_part4
from scratch.aoi.aoi_p5_fsm import generate_part5
from scratch.aoi.aoi_p6_alarms import generate_part6
from scratch.aoi.aoi_p7_safety import generate_part7
from scratch.aoi.aoi_p8_telemetry import generate_part8

import validate_iec

def main():
    print("--- STEP 1: Generating Structured Text Phases 1 through 8 ---")
    p1 = generate_part1()
    p2 = generate_part2()
    p3 = generate_part3()
    p4 = generate_part4()
    p5 = generate_part5()
    p6 = generate_part6()
    p7 = generate_part7()
    p8 = generate_part8()

    full_st = "\n\n".join([p1, p2, p3, p4, p5, p6, p7, p8])
    char_count = len(full_st)
    line_count = len(full_st.splitlines())
    print(f"Total Structured Text Length: {char_count:,} characters across {line_count:,} lines.")

    print("\n--- STEP 2: Running Strict Parity & Syntax Verification ---")
    v_result = validate_iec.check_parity(full_st, min_chars=350000, max_chars=500000)
    print(f"Verdict: {v_result['verdict']}")
    print(f"Errors ({len(v_result['errors'])}): {v_result['errors']}")
    print(f"Warnings ({len(v_result['warnings'])}): {v_result['warnings']}")
    print(f"Audit Counts: {v_result['counts']}")

    if v_result["verdict"] != "PASS" or v_result["errors"]:
        print("ERROR: Parity check failed! Aborting save.")
        sys.exit(1)

    print("\n--- STEP 3: Packaging into Target Swarm JSON Format ---")
    user_prompt = r"""You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and high-speed electronics surface mount technology (SMT) vision inspection automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Electronics & Semiconductor Packaging (SMT Printed Circuit Board Assembly & Automated Optical Inspection)
- **Target Asset**: Automated High-Speed Dual-Lane 3D Automated Optical Inspection (AOI) Machine (12-Megapixel Telecentric Camera, 8-Segment Multi-Angle RGBW Dome Illuminator, Quad High-Resolution Digital Moire Pattern Projectors, 01005 Chip Component to 50 mm Fine-Pitch BGA/QFN Inspection, 0.2 um Z-Height Optical Metrology) with Linear Motor Dual-Gantry Kinematics (2.5 m/s, 20 m/s2 acceleration), Real-Time Dynamic Substrate Warpage Laser Surface Mapping, Solder Fillet Meniscus Curvature / Lifted Lead Feature Extractor, Closed-Loop Upstream Pick-and-Place Machine Placement Offset Corrections (Delta X, Delta Y, Theta), and ISO 13849-1 Category 4 PL e Dual-Channel Laser/Gantry Guard Interlocks.
- **Target Function Block**: `FB_Electronics_SMT_3D_AOI_VisionInspection`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pure, unrolled, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).
- **Target File**: Save the finalized dataset JSON to `data/swarm_raw/agent_<uuid>.json` (generate a unique 8-character hex UUID).

### CYBER-PHYSICAL & MATHEMATICAL RIGOR:
1. **P1 (Header & Variables)**:
   - ≥350 declared variables (VAR_INPUT, VAR_OUTPUT, VAR_IN_OUT, VAR).
   - Every variable comment MUST include explicit bracketed physical engineering units: `[um]`, `[nm]`, `[mm]`, `[m/s]`, `[m/s2]`, `[deg]`, `[rad]`, `[bar]`, `[ms]`, `[mA]`, `[%]`, `[mW/cm2]`.
2. **P2 (2oo3 TMR Voting & Discrepancy Filtering)**:
   - Multi-channel 2oo3 Triple Modular Redundancy for linear motor optical encoder position feedback (X/Y/Z gantry 3x glass scales), PCB pneumatic edge clamping pressure (3x piezoresistive transmitters), strobe LED illuminator current sensors (3x current monitors), camera trigger clock synchronization monitors, and board warpage laser distance transducers.
   - Dynamic deviation thresholds, discrepancy timers (`TON`), bumpless failover, degradation alarm flags.
3. **P3 (8x8 Discrete State-Space & Cyber-Physical Observer)**:
   - State-space propagation $x_{k+1} = A x_k + B u_k$ unrolled with full matrices for: X/Y gantry position errors, Z-height focal distance, optical strobe flux intensity, PCB warpage height variation ($z_{warp}$), solder fillet wetting angle ($\theta_w$), component placement rotation error ($\Delta \theta$), and gantry settling vibration amplitude.
   - 4-Bucket phase-shifting profilometry height reconstruction equations, Young-Laplace solder wetting meniscus profile equations, thin-plate spline substrate warpage mapping.
4. **P4 (Receding-Horizon Model Predictive Control - MPC)**:
   - Horizon $N=8$, unrolled forward state trajectories, backward adjoint costate recursion ($\lambda_k$), projected gradient descent control updates for linear motor drive current setpoints, Z-axis auto-focus voice coil actuator, and multi-angle LED dome strobe intensity levels.
   - Slew rate limits, anti-jerk trajectory shaping, and quadratic cost penalty matrices $Q, R, P$.
5. **P5 (Deterministic PackML Finite State Machine)**:
   - 17-state deterministic PackML FSM (`CASE ePackMLState OF`): STOPPED, STARTING, IDLE, SUSPENDING, SUSPENDED, UNSUSPENDING, HOLDING, HELD, UNHOLDING, EXECUTE (with 12 unrolled inspection phases: PCB Dual-Lane Infeed & Clamping, Fiducial Laser Alignment & Global Offset Calc, 16-Point Board Warpage Pre-Scan, High-Speed Serpentine FOV Trajectory Execution, Multi-Angle Strobe & Moire Burst Acquisition, 3D Solder Fillet Feature Extraction, Solder Joint Defect Classification, Upstream Placement Correction Packet Assembly, Barcode Scanning & MES Line Logging, Defect Review Station Packet Dispatch, PCB Unclamp & Outfeed Handshake, Optical Calibration Verification).
6. **P6 (ANSI/ISA-18.2 Multi-Tier Alarm Matrix)**:
   - Exhaustive High-High (HH), High (H), Low (L), Low-Low (LL) limit evaluations with deadband hysteresis and debounce timers for lifted lead defect (> 30 um), component coplanarity failure, solder bridging, false call rate threshold, camera trigger timeout, and pneumatic clamp pressure loss.
7. **P7 (ISO 13849-1 Cat 4 PL e / SIL 3 Safety Instrumented Functions)**:
   - Dual-channel safety cover interlocks with magnetic monitoring (< 15 ms), infeed/outfeed safety light curtains with muting sensors, linear motor emergency dynamic braking & Safe Torque Off (STO), and pneumatic clamp anti-pinch check valves.
8. **P8 (32-Bit Telemetry, SPC & Circular Quality Buffering)**:
   - Packed bitfield status words (`dwStatusWord1..4`, `dwAlarmWord1..8`), rolling 50-board circular buffer statistical process control (SPC) for solder height Mean, Standard Deviation, and $C_p, C_{pk}$, OEE totalizers, and component defect Pareto telemetry."""

    assistant_code = f"```iec-st\n{full_st}\n```"

    record = {
        "domain": "electronics_smt",
        "subdomain": "3d_aoi_inspection",
        "system": "FB_Electronics_SMT_3D_AOI_VisionInspection",
        "char_count": char_count,
        "verification": v_result,
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    uuid_str = uuid.uuid4().hex[:8]
    output_path = Path("data/swarm_raw") / f"agent_{uuid_str}.json"
    os.makedirs(output_path.parent, exist_ok=True)

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset record to {output_path}")

    print("\n--- STEP 4: Validating Saved JSON Dataset with validate_iec.py ---")
    json_errors = validate_iec.validate_json_file(output_path, min_chars=350000, max_chars=500000)
    if json_errors:
        print("JSON VALIDATION FAILED with errors:")
        for err in json_errors:
            print(" -", err)
        sys.exit(1)
    else:
        print("SAVED JSON FILE PASSED ALL VALIDATION CHECKS WITH ZERO ERRORS!")

if __name__ == "__main__":
    main()
