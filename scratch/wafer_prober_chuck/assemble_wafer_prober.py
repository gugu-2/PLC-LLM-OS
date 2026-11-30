# -*- coding: utf-8 -*-
"""
assemble_wafer_prober.py - Assembler, Validator, and JSON Packager
for FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard
"""

import sys
import os
import uuid
import json
import subprocess
from pathlib import Path

# Add scratch path and root
script_dir = Path(__file__).parent.resolve()
workspace_root = script_dir.parent.parent.resolve()
sys.path.append(str(script_dir))
sys.path.append(str(workspace_root))

import gen_header_io_var
import gen_phase1_tmr
import gen_phase2_state_space
import gen_phase3_mpc
import gen_phase4_thermal_scrub
import gen_phase5_packml
import gen_phase6_alarms
import gen_phase7_safety
import gen_phase8_spc
import gen_phase9_telemetry
import validate_iec

def main():
    print("=== Assembling FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard ===")
    
    parts = [
        gen_header_io_var.generate_header(),
        gen_header_io_var.generate_var_input(),
        gen_header_io_var.generate_var_output(),
        gen_header_io_var.generate_var(),
        gen_phase1_tmr.generate_phase1_tmr(),
        gen_phase2_state_space.generate_phase2_state_space(),
        gen_phase3_mpc.generate_phase3_mpc(),
        gen_phase4_thermal_scrub.generate_phase4_thermal_scrub(),
        gen_phase5_packml.generate_phase5_packml(),
        gen_phase6_alarms.generate_phase6_alarms(),
        gen_phase7_safety.generate_phase7_safety(),
        gen_phase8_spc.generate_phase8_spc(),
        gen_phase9_telemetry.generate_phase9_telemetry()
    ]
    
    st_code = "\n".join(parts)
    char_count = len(st_code)
    line_count = len(st_code.splitlines())
    
    print(f"Assembly complete: {char_count:,} characters, {line_count:,} lines.")
    
    # 1. Parity validation on raw code
    res = validate_iec.check_parity(st_code, min_chars=350000, max_chars=480000)
    print(f"Parity Verdict: {res['verdict']}")
    print(f"Counts: {res['counts']}")
    if res["errors"]:
        print("PARITY ERRORS DETECTED:")
        for err in res["errors"]:
            print(f"  - {err}")
        sys.exit(1)
        
    # 2. Save .st file
    st_path = script_dir / "FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard.st"
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"Structured Text saved to {st_path}")
    
    # 3. Create JSON record
    agent_id = uuid.uuid4().hex[:8]
    json_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    user_prompt = """Generate an ultra-exhaustive, production-grade IEC 61131-3 Structured Text FUNCTION_BLOCK for an Electronics & Semiconductor Packaging automation asset: 300mm Automated Semiconductor Wafer Prober Station with Precision Thermal Chuck & High-Density Probe Card.

Asset Technical Specifications:
- 300mm Multi-Zone Vacuum Thermal Chuck (-40.0 deg C to +175.0 deg C) featuring 3-zone thermoelectric Peltier arrays (Center, Middle, Outer) with dynamic edge convective heat loss compensation and secondary plate heat exchanger Galden HT-135 dielectric chilled liquid proportional valve cascade.
- Sub-Micron Multi-Axis Motion Control: Linear servo motor air bearing stages (XYZ) with 0.005 um optical encoders, direct-drive rotary theta stage, and 3-point piezoelectric flexure tripod actuators (PZT 1, PZT 2, PZT 3) providing active wafer planarization and tilt pitch/roll angle nulling (< 1.0 urad).
- High-Density 25,000-Pin Vertical MEMS Probe Card with contact overdrive force and Z touchdown detection, compliant beam spring deflection, and native Al2O3 / CuOx passivation film breakthrough energy integration.
- Dedicated 4-Wire Diagnostic Kelvin Contact Resistance Observer across diagnostic pin pairs.
- Pattern Recognition Optical Wafer Alignment and Confocal Chromatic Laser Profilometry Probe Tip Scrub Mark Analysis (scrub length, width, trench penetration depth, and displaced trench volume).
- Dynamic N2 Purge Dew-Point Environmental Chamber with chilled mirror optical hygrometer, Magnus-Tetens psychrometric margin evaluation, and condensation prevention safety interlocks.
- Autonomous Probe Pin Scrub Cleaning Module on dedicated micro-abrasive ceramic film with cumulative touchdown tracking.
- Triple Modular Redundant (2oo3 TMR) sensor voting across 4 critical triads (Thermal Chuck Temp, Contact Overdrive Force, Chuck Vacuum Level, Kelvin Contact Resistance) with pairwise discrepancy timers, noise variance tracking, and bumpless degradation to 2oo2 average mode.
- 8-State First-Principles Cyber-Physical Discrete State-Space Model and Luenberger Observer (x[k+1] = A*x[k] + B*u[k] + L*(y - C*x - D*u)) with observability Gramian verification.
- Unrolled Receding-Horizon Model Predictive Control (MPC) with prediction horizon N=8, quadratic cost minimization, adjoint costate propagation, and projected gradient descent with box constraints and actuator slew limits.
- Deterministic 17-Stage ANSI/ISA-TR88.00.02 (PackML) Production Finite State Machine covering the full automated wafer probing lifecycle across 840 die sites.
- ANSI/ISA-18.2 Process Alarm Management Suite across 24 prioritized alarms with deadband hysteresis, debounce timers, first-out trapping, operator shelving, and priority escalation.
- ISO 13849-1 Category 4 / PL e Safety Instrumented System (SIS / SIF) with dual-channel cross-monitoring, discrepancy timers, redundant thermal cutoff SSR, Safely-Limited Speed (SLS), Safely-Limited Position (SLP), and Safe Torque Off (STO).
- Rolling 50-Wafer Statistical Process Control (SPC) engine evaluating sample mean, unbiased variance, 6-iteration Newton-Raphson standard deviation, process capability indices (Cp, Cpk), and Nelson control rules 1, 2, 3.
- 32-bit bit-packed industrial telemetry, diagnostics, and SECS/GEM fieldbus registers."""

    assistant_response = f"```iec-st\n{st_code}\n```"
    
    record = {
        "domain": "Electronics & Semiconductor Packaging (300mm Automated Semiconductor Wafer Prober Station)",
        "asset": "300mm Automated Semiconductor Wafer Prober Station with Precision Thermal Chuck & High-Density Probe Card",
        "function_block": "FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard",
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
        
    print(f"JSON record successfully saved to {json_path}")
    
    # 4. Validate saved JSON with validate_iec.py
    print(f"Validating {json_path} with validate_iec.py...")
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
        print(f"EXACT_ST_CHARS: {char_count}")
        print(f"EXACT_ST_LINES: {line_count}")

if __name__ == "__main__":
    main()
