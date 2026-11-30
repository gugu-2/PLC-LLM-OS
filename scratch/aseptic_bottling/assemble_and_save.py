#!/usr/bin/env python3
"""
scratch/aseptic_bottling/assemble_and_save.py
Assembles all 8 phases into FB_FoodBev_AsepticBottling_NetWeightMonoblock,
validates syntax, parity, and character bounds, and exports to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import uuid
import json
from pathlib import Path

# Add script dir and project root to path
script_dir = Path(__file__).resolve().parent
sys.path.insert(0, str(script_dir))
sys.path.insert(0, str(script_dir.parent.parent))

import aseptic_p1_vars
import aseptic_p2_tmr
import aseptic_p3_observer
import aseptic_p4_mpc
import aseptic_p5_fsm
import aseptic_p6_alarms
import aseptic_p7_safety
import aseptic_p8_telemetry
from validate_iec import check_parity, validate_json_file

def assemble_st_code() -> str:
    sections = [
        aseptic_p1_vars.generate_phase1_vars(),
        aseptic_p2_tmr.generate_phase2_tmr(),
        aseptic_p3_observer.generate_phase3_observer(),
        aseptic_p4_mpc.generate_phase4_mpc(),
        aseptic_p5_fsm.generate_phase5_fsm(),
        aseptic_p6_alarms.generate_phase6_alarms(),
        aseptic_p7_safety.generate_phase7_safety(),
        aseptic_p8_telemetry.generate_phase8_telemetry(),
        "END_FUNCTION_BLOCK"
    ]
    return "\n".join(sections)

def main():
    print("=== Assembling IEC 61131-3 Structured Text Function Block ===")
    st_code = assemble_st_code()
    char_count = len(st_code)
    lines_count = len(st_code.splitlines())
    print(f"Generated ST Function Block: {char_count:,} characters, {lines_count:,} lines.")

    # Parity check on raw code
    print("\n=== Running Parity and Syntax Verification ===")
    parity_res = check_parity(st_code, min_chars=350000, max_chars=480000)
    print(f"Verdict: {parity_res['verdict']}")
    print(f"Errors: {parity_res['errors']}")
    print(f"Warnings: {parity_res['warnings']}")
    print(f"Counts: {parity_res['counts']}")

    if parity_res['verdict'] != 'PASS':
        print("PARITY VERIFICATION FAILED! Aborting save.")
        sys.exit(1)

    # Save raw ST file for validation
    st_filepath = script_dir / "FB_FoodBev_AsepticBottling_NetWeightMonoblock.st"
    with open(st_filepath, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"Saved raw ST to {st_filepath}")

    # Format into Assistant response
    assistant_content = f"```iec-st\n{st_code}\n```"

    user_prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and high-speed aseptic rotary bottling packaging automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Food & Beverage Processing (High-Speed Rotary Aseptic Bottling & Electronic Net-Weight Dosing)
- **Target Asset**: High-Speed Rotary Aseptic Liquid Bottling Monoblock (72-Head Electronic Load Cell Net-Weight Dosing, 60,000 bottles/hour, Isolator Cleanroom Class 100 / ISO 5, Vaporized Hydrogen Peroxide VHP Decontamination) with Dynamic Load Cell Coriolis Mass Flow Observer, Anti-Drip Bottom-Up Nozzle Servomotor Profile Tracking, Nitrogen Dosing Headspace De-Oxygenation (< 0.3 ppm O2), Automated CIP/SIP Caustic/Steam Sanitization Validation, and Category 4 PL e Isolator Enclosure Interlocks.
- **Target Function Block**: `FB_FoodBev_AsepticBottling_NetWeightMonoblock`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pure, unrolled, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).
- **Target File**: Save the finalized dataset JSON to `data/swarm_raw/agent_<uuid>.json` (generate a unique 8-character hex UUID).

### CYBER-PHYSICAL & MATHEMATICAL RIGOR:
1. **P1 (Header & Variables)**:
   - ≥350 declared variables (VAR_INPUT, VAR_OUTPUT, VAR_IN_OUT, VAR).
   - Every variable comment MUST include explicit bracketed physical engineering units: `[g]`, `[mg]`, `[ml]`, `[bar]`, `[deg C]`, `[ppm]`, `[rpm]`, `[ms]`, `[l/min]`, `[%]`, `[m3/h]`, `[Pa]`.
2. **P2 (2oo3 TMR Voting & Discrepancy Filtering)**:
   - Multi-channel 2oo3 Triple Modular Redundancy for product supply manifold pressure transmitters (3x sanitary diaphragm transmitters), isolator chamber positive overpressure differential sensors (3x micro-differential pressure sensors), sterile air HEPA plenum velocity transmitters (3x hot-wire anemometers), product feed temperature RTDs (3x Pt100 sensors), and VHP concentration gas sensors.
   - Dynamic deviation thresholds, discrepancy timers (`TON`), bumpless failover, degradation alarm flags.
3. **P3 (8x8 Discrete State-Space & Cyber-Physical Observer)**:
   - State-space propagation $x_{k+1} = A x_k + B u_k$ unrolled with full matrices for: filling valve product mass flow, container fill level ($h_{liq}$), nozzle vertical diving position ($z_{nozzle}$), isolator chamber static pressure ($P_{iso}$), liquid foaming height, supply manifold pressure, sterile air HEPA face velocity, and dissolved oxygen concentration ($DO$).
   - Torricelli-Bernoulli non-linear valve throttling with dynamic discharge coefficient, Young-Laplace bubble foam surface tension decay model, and Navier-Stokes boundary layer nozzle diving kinematics.
4. **P4 (Receding-Horizon Model Predictive Control - MPC)**:
   - Horizon $N=8$, unrolled forward state trajectories, backward adjoint costate recursion ($\lambda_k$), projected gradient descent control updates for 72 electronic filling valve piezo actuators, nozzle vertical servo lift drives, manifold pressure proportional regulation valve, and sterile air fan VFD speed.
   - Net-weight precision tolerance < ±0.5 g, anti-foaming nozzle diving velocity tracking, and quadratic cost penalty matrices $Q, R, P$.
5. **P5 (Deterministic PackML Finite State Machine)**:
   - 17-state deterministic PackML FSM (`CASE ePackMLState OF`): STOPPED, STARTING, IDLE, SUSPENDING, SUSPENDED, UNSUSPENDING, HOLDING, HELD, UNHOLDING, EXECUTE (with 12 unrolled aseptic bottling phases: Isolator Chamber VHP Sterilization Cycle, Sterile Air Purge Aeration, Infeed Bottle De-Dusting & Ionized Air Cleaning, Infeed Starwheel Tare Weight Acquisition, Nozzle Synchronous Diving Search, Fast Gross Weight Filling (80% volume), Slow Fine Trim Weight Dosing (100% target), Anti-Drip Vacuum Snift & Nozzle Retract, Liquid Nitrogen Droplet Injection, High-Speed Capper Turret Transfer, Outfeed Gross Weight Check-Weighing, Defective Bottle High-Speed Reject Handshake).
6. **P6 (ANSI/ISA-18.2 Multi-Tier Alarm Matrix)**:
   - Exhaustive High-High (HH), High (H), Low (L), Low-Low (LL) limit evaluations with deadband hysteresis and debounce timers for under-fill / over-fill weight rejects (> ±1.5 g), isolator chamber pressure collapse (< 25 Pa), VHP vapor leak, sterile air temperature violation, and filling valve response latency.
7. **P7 (ISO 13849-1 Cat 4 PL e / SIL 3 Safety Instrumented Functions)**:
   - Isolator glove port safety light curtains, chamber hermetic door dual-channel safety locks (< 15 ms), emergency sterile air damper fast-close, VHP catalytic scrubber bypass isolation, and Safe Torque Off (STO) carousel drive interlocks.
8. **P8 (32-Bit Telemetry, SPC & Circular Quality Buffering)**:
   - Packed bitfield status words (`dwStatusWord1..4`, `dwAlarmWord1..8`), rolling 72-station statistical process control (SPC) for net fill weight Mean, Standard Deviation, and $C_p, C_{pk}$, individual valve calibration offset tables, and OEE totalizers."""

    agent_uuid = uuid.uuid4().hex[:8]
    json_filename = f"agent_{agent_uuid}.json"
    output_dir = Path("data/swarm_raw")
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / json_filename

    record = {
        "domain": "food_beverage",
        "subdomain": "aseptic_rotary_bottling",
        "system": "FB_FoodBev_AsepticBottling_NetWeightMonoblock",
        "char_count": char_count,
        "verification": {
            "verdict": parity_res["verdict"],
            "counts": parity_res["counts"]
        },
        "messages": [
            {
                "role": "user",
                "content": user_prompt
            },
            {
                "role": "assistant",
                "content": assistant_content
            }
        ]
    }

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSuccessfully written dataset to {output_path} ({os.path.getsize(output_path):,} bytes).")

    # Validate the written JSON file
    print(f"\n=== Running Final validate_json_file on {output_path} ===")
    json_errors = validate_json_file(output_path, min_chars=350000, max_chars=480000)
    if json_errors:
        print(f"JSON VALIDATION FAILED: {json_errors}")
        sys.exit(1)
    else:
        print(f"JSON VALIDATION PASSED! 0 errors detected.")

if __name__ == "__main__":
    main()
