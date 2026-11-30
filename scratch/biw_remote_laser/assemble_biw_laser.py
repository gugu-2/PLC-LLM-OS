# -*- coding: utf-8 -*-
"""
assemble_biw_laser.py - Assembler, Validator, and JSON Packager
for FB_Automotive_BIW_RemoteLaserWelding_DynamicScanner
"""

import sys
import os
import uuid
import json
import subprocess
from pathlib import Path

# Add scratch path
script_dir = Path(__file__).parent.resolve()
sys.path.append(str(script_dir))
sys.path.append(str(script_dir.parent.parent))

import gen_header_io_var
import gen_phase1_tmr
import gen_phase2_state_space
import gen_phase3_mpc
import gen_phase4_wobble
import gen_phase5_packml
import gen_phase6_alarms
import gen_phase7_safety
import gen_phase8_spc
import gen_phase9_telemetry
import validate_iec

def main():
    print("=== Assembling FB_Automotive_BIW_RemoteLaserWelding_DynamicScanner ===")
    
    parts = [
        gen_header_io_var.generate_header(),
        gen_header_io_var.generate_var_input(),
        gen_header_io_var.generate_var_output(),
        gen_header_io_var.generate_var(),
        gen_phase1_tmr.generate_phase1_tmr(),
        gen_phase2_state_space.generate_phase2_state_space(),
        gen_phase3_mpc.generate_phase3_mpc(),
        gen_phase4_wobble.generate_phase4_wobble(),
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
    st_path = script_dir / "FB_Automotive_BIW_RemoteLaserWelding_DynamicScanner.st"
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"Structured Text saved to {st_path}")
    
    # 3. Create JSON record
    agent_id = uuid.uuid4().hex[:8]
    json_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    user_prompt = """Generate an ultra-exhaustive, production-grade IEC 61131-3 Structured Text FUNCTION_BLOCK for an Automotive Body-in-White (BIW) Robotic Remote Laser Welding Cell with 3D Dynamic Galvanometer Scanner Optics.

Asset Specification:
- High-power continuous-wave Fiber Laser Source (8.0 kW max optical power, back-reflection monitoring, power modulation).
- 3D Dynamic Galvanometer Scanner Optics (X-galvo, Y-galvo, moving-coil linear collimator dynamic z-shifter, 500x500x200 mm scan volume).
- Coaxial Spectral-Domain Optical Coherence Tomography (OCT) Weld Pool Penetration Observer (keyhole depth tracking, lack-of-fusion and blowout detection).
- Real-time High-Speed Vision Seam Tracking (dx, dy, gap width, mismatch, seam tangent angle).
- Dynamic Multi-Axis Wobble Trajectory Generation (Circular, Elliptical, Figure-8 Lemniscate of Gerono, Transverse Harmonic, gap-bridging adaptive amplitude modulation).
- Zinc Vapor Degassing Management in galvanized steel BIW assembly.
- Pneumatic Body-in-White Fixture Clamping with toggle clamp monitoring and LVDT sheet metal gap measurement.
- Triple Modular Redundant (2oo3 TMR) sensor voting across 4 critical triads (Laser Power, Scanner Temp, OCT Keyhole Depth, Pneumatic Pressure) with bumpless degradation.
- 8-State First-Principles Cyber-Physical Discrete State-Space Model and Observer.
- Unrolled Receding-Horizon Model Predictive Control (MPC) with prediction horizon N=8, quadratic cost minimization, adjoint costate propagation, and projected gradient descent.
- Deterministic 17-Stage ANSI/ISA-TR88.00.02 (PackML) Production Finite State Machine.
- ANSI/ISA-18.2 Process Alarm Management Engine across 24 prioritized alarms.
- ISO 13849-1 Category 4 / PL e Safety Instrumented System (SIS) dual-channel cross-monitoring and discrepancy timers.
- Rolling 50-batch Statistical Process Control (SPC) engine evaluating mean, variance, standard deviation via Newton-Raphson, Cp, and Cpk capability metrics.
- 32-bit bit-packed industrial telemetry and fieldbus gateway registers."""

    assistant_response = f"```iec-st\n{st_code}\n```"
    
    record = {
        "domain": "Automotive & Commercial Vehicles (Robotic Remote Laser Welding)",
        "asset": "Robotic Remote Laser Welding Cell with 3D Dynamic Galvanometer Scanner Optics",
        "function_block": "FB_Automotive_BIW_RemoteLaserWelding_DynamicScanner",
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
    
    workspace_root = script_dir.parent.parent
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

if __name__ == "__main__":
    main()
