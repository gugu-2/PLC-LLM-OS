# -*- coding: utf-8 -*-
"""
assemble_wave_soldering.py - Assembler, Validator, and JSON Packager
for FB_Electronics_SMT_WaveSoldering_DualWave_N2Inertion
"""

import sys
import os
import uuid
import json
import subprocess
from pathlib import Path

# Add paths
script_dir = Path(__file__).parent.resolve()
workspace_root = script_dir.parent.parent
sys.path.append(str(script_dir))
sys.path.append(str(workspace_root))

import gen_header_io_var
import gen_phase1_tmr
import gen_phase2_state_space
import gen_phase3_mpc
import gen_phase4_wave_fluxer
import gen_phase5_packml
import gen_phase6_alarms
import gen_phase7_safety
import gen_phase8_spc
import gen_phase9_telemetry
import validate_iec

def main():
    print("=== Assembling FB_Electronics_SMT_WaveSoldering_DualWave_N2Inertion ===")

    parts = [
        ("header", gen_header_io_var.generate_header()),
        ("var_input", gen_header_io_var.generate_var_input()),
        ("var_output", gen_header_io_var.generate_var_output()),
        ("var", gen_header_io_var.generate_var()),
        ("phase1_tmr", gen_phase1_tmr.generate_phase1_tmr()),
        ("phase2_state_space", gen_phase2_state_space.generate_phase2_state_space()),
        ("phase3_mpc", gen_phase3_mpc.generate_phase3_mpc()),
        ("phase4_wave_fluxer", gen_phase4_wave_fluxer.generate_phase4_wave_fluxer()),
        ("phase5_packml", gen_phase5_packml.generate_phase5_packml()),
        ("phase6_alarms", gen_phase6_alarms.generate_phase6_alarms()),
        ("phase7_safety", gen_phase7_safety.generate_phase7_safety()),
        ("phase8_spc", gen_phase8_spc.generate_phase8_spc()),
        ("phase9_telemetry", gen_phase9_telemetry.generate_phase9_telemetry())
    ]

    total_chars = 0
    st_parts = []
    for name, content in parts:
        part_len = len(content)
        total_chars += part_len
        st_parts.append(content)
        print(f"  [{name:22s}] : {part_len:8,d} characters")

    st_code = "\n".join(st_parts)
    char_count = len(st_code)
    line_count = len(st_code.splitlines())

    print(f"\nAssembly complete: {char_count:,} characters, {line_count:,} lines.")

    # 1. Parity validation on raw code
    print("\n--- Running validate_iec.check_parity ---")
    res = validate_iec.check_parity(st_code, min_chars=350000, max_chars=480000)
    print(f"Parity Verdict: {res['verdict']}")
    print(f"Counts: {res['counts']}")
    if res["warnings"]:
        print(f"Warnings: {res['warnings']}")
    if res["errors"]:
        print("PARITY ERRORS DETECTED:")
        for err in res["errors"]:
            print(f"  - {err}")
        sys.exit(1)

    # 2. Save .st file
    st_path = script_dir / "FB_Electronics_SMT_WaveSoldering_DualWave_N2Inertion.st"
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"\nStructured Text saved to {st_path}")

    # 3. Create JSON record
    agent_id = uuid.uuid4().hex[:8]
    json_filename = f"data/swarm_raw/agent_{agent_id}.json"

    user_prompt = """Generate an ultra-exhaustive, production-grade IEC 61131-3 Structured Text FUNCTION_BLOCK for an Electronics & SMT Manufacturing asset:
Heavy-Duty Electronics SMT Dual-Wave Soldering Machine with Complete N2 Inert Gas Boundary (Ultrasonic Micro-Drop Spray Fluxer with Active X-Y Servo Scanning, 4-Stage Bottom & Top Quartz IR / Forced Convection Preheat Tunnel with Dynamic PCB Top-Side Pyrometer Cascade, Dual Electromagnetic Solder Pump Pots with High-Velocity Turbulent Chip Wave & Ultra-Flat Laminar Finishing Wave, Closed-Loop N2 Inertion Tunnel maintaining O2 < 50 ppm with Lambda Oxygen Probes, Auto Solder Bar Feed & Dross Reduction System, and Cat 4 PL e Interlocks).

Target Function Block: FB_Electronics_SMT_WaveSoldering_DualWave_N2Inertion

Asset Specification & Control Requirements:
1. Ultrasonic Micro-Drop Spray Fluxer with Active X-Y Servo Scanning:
   - High-frequency piezoceramic ultrasonic atomizing nozzle (60 kHz resonance), Lang droplet model (D_32 ~ 28.5 um).
   - Dual-axis linear servo scanning (transverse raster and stroke tracking), positive-displacement flow metering [ml/min].
   - In-line specific gravity hydrometer for alcohol evaporation detection, VOC flammability extraction monitoring.
2. 4-Stage Bottom & Top Quartz IR / Forced Convection Preheat Tunnel:
   - 4 independent thermal zones with Bottom Quartz IR elements and Top forced convection blowers.
   - Dynamic PCB Top-Side Pyrometer Cascade enforcing thermal ramp rate limits (1.50 - 2.20 deg C/s) to prevent component thermal shock.
3. Dual Electromagnetic Solder Pump Pots with Dual-Wave Hydrodynamics:
   - 550 kg Lead-Free SAC305 molten reservoir (operating at 255.0 to 265.0 deg C).
   - Primary Turbulent Chip Wave (high-velocity crest breaking SMD shadow zones, dynamic kinetic head).
   - Secondary Ultra-Flat Laminar Finishing Wave (smooth parabolic peel-back drainage, bridging prevention).
   - Dynamic solder contact length and dwell time calculation (t_dwell = L_contact / v_conveyor).
4. Closed-Loop N2 Inert Gas Boundary Tunnel (O2 < 50 ppm):
   - Hermetic tunnel with entry/exit gas knife curtains, proportional MFC valves over preheat and wave chambers.
   - Dynamic mass balance inerting cascade and positive differential pressure regulation (8.0 to 20.0 Pa).
5. Automatic Solder Bar Feeder & Motorized Dross Reduction Skimmer:
   - Pot liquid level displacement monitoring, motorized bar advance, and periodic dross paddle sweep cycle.
6. Precision Titanium Finger Chain Conveyor System:
   - Motorized width adjustment, servo chain speed control, and motorized chassis inclination (5.0 to 7.0 deg).
7. 2oo3 Triple Modular Redundancy (TMR) Sensor Voting Suite:
   - 4 critical triads: Molten Solder Pot Temperatures (TC-A/B/C), Wave Chamber Residual O2 (O2-A/B/C), PCB Exit Pyrometers (A/B/C), and N2 Supply Pressures (A/B/C).
   - Median voting, discrepancy timers, bumpless first-order filtering, and graceful degradation to 2oo2.
8. 8-State Cyber-Physical Discrete State-Space Model and Observer:
   - x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k] with Kalman observer innovation update.
9. Unrolled Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8):
   - Quadratic cost functional minimization, discrete adjoint costate backpropagation, Projected Gradient Descent (PGD), and actuator box/slew rate limits.
10. Deterministic 17-Stage ANSI/ISA-TR88.00.02 (PackML) Finite State Machine:
    - Complete production lifecycle coordination: Cleared, Stopped, Starting, Idle, Suspended, Suspending, Unsuspending, Execute, Stopping, Aborting, Aborted, Holding, Held, Unholding, Completing, Complete, Resetting.
11. ANSI/ISA-18.2 Multi-Tier Process Alarm Management Suite:
    - 24 prioritized alarms with deadband hysteresis, debounce timers, latches, and priority escalation.
12. ISO 13849-1 Category 4 / PL e Safety Instrumented System (SIS / SIF):
    - Dual-channel cross-monitoring for E-Stops, hoods, hardware thermal switches, exhaust airflow, and ambient O2 depletion (< 50 ms discrepancy trip).
13. Rolling 50-Batch Statistical Process Control (SPC) Engine:
    - Online sample mean, sample variance, Newton-Raphson standard deviation, Cp, and Cpk capability metrics for 4 quality attributes.
14. 32-Bit Bit-Packed Industrial Telemetry & Fieldbus Registers:
    - Mapped status, diagnostic, and alarm words for PROFINET / EtherCAT fieldbus communications."""

    assistant_response = f"```iec-st\n{st_code}\n```"

    record = {
        "domain": "Electronics & SMT Manufacturing (High-Volume Dual-Wave Soldering Machine with Full N2 Inertion)",
        "asset": "Heavy-Duty Electronics SMT Dual-Wave Soldering Machine with Complete N2 Inert Gas Boundary",
        "function_block": "FB_Electronics_SMT_WaveSoldering_DualWave_N2Inertion",
        "char_count": char_count,
        "line_count": line_count,
        "agent_uuid": agent_id,
        "messages": [
            {
                "role": "user",
                "content": user_prompt
            },
            {
                "role": "assistant",
                "content": assistant_response
            }
        ]
    }

    json_path = workspace_root / json_filename
    json_path.parent.mkdir(parents=True, exist_ok=True)

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nJSON record successfully saved to {json_path}")

    # 4. Validate saved JSON with validate_iec.py
    print(f"\nValidating {json_path} with validate_iec.py...")
    errs = validate_iec.validate_json_file(json_path, min_chars=350000, max_chars=480000)
    if errs:
        print("VALIDATION ERRORS ON JSON:")
        for e in errs:
            print(f"  - {e}")
        sys.exit(1)
    else:
        print(">>> ALL JSON VALIDATION CHECKS PASSED WITH 0 ERRORS! <<<")
        print(f"AGENT_UUID: {agent_id}")
        print(f"FINAL_JSON_FILE: {json_filename}")
        print(f"EXACT_ST_CHARS: {char_count:,}")
        print(f"EXACT_ST_LINES: {line_count:,}")

if __name__ == "__main__":
    main()
