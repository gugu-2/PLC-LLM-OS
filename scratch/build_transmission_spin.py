#!/usr/bin/env python3
"""
scratch/build_transmission_spin.py
Assembles all modular parts of FB_Automotive_Powertrain_TransmissionEOL_SpinTest15kRPM,
validates the syntax with validate_iec.py, and saves the final JSON dataset to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import uuid
import json
import subprocess
from pathlib import Path

# Add scratch/transmission to python search path
sys.path.insert(0, str(Path("scratch/transmission").resolve()))

import trans_p1_vars
import trans_p1b_init
import trans_p2_tmr
import trans_p3_observer
import trans_p4_mpc
import trans_p5_fsm
import trans_p6_alarms
import trans_p7_safety
import trans_p8_telemetry

def assemble_function_block():
    sections = [
        trans_p1_vars.generate_header_and_vars(),
        trans_p1b_init.generate_cold_start_init(),
        trans_p2_tmr.generate_phase1_tmr(),
        trans_p3_observer.generate_phase2_observer(),
        trans_p4_mpc.generate_phase3_mpc(),
        trans_p5_fsm.generate_phase4_fsm(),
        trans_p6_alarms.generate_phase5_alarms(),
        trans_p7_safety.generate_phase6_safety(),
        trans_p8_telemetry.generate_phase7_telemetry(),
        "END_FUNCTION_BLOCK\n"
    ]
    return "\n".join(sections)

def main():
    print("=== Assembling FB_Automotive_Powertrain_TransmissionEOL_SpinTest15kRPM ===")
    st_code = assemble_function_block()
    total_chars = len(st_code)
    total_lines = len(st_code.splitlines())
    print(f"Total Assembled Character Count: {total_chars:,} characters")
    print(f"Total Lines: {total_lines:,} lines")

    if total_chars < 250000:
        print(f"ERROR: Character count {total_chars:,} is below required 250,000!")
        sys.exit(1)
    if total_chars > 450000:
        print(f"ERROR: Character count {total_chars:,} exceeds maximum 450,000!")
        sys.exit(1)

    # Save to temp file for validation
    temp_st_file = Path("scratch/test_trans_spin.st")
    temp_st_file.write_text(st_code, encoding="utf-8")
    print(f"Wrote temporary ST file to {temp_st_file}")

    # Run validate_iec.py
    cmd = [sys.executable, "validate_iec.py", str(temp_st_file), "--min-chars", "200000"]
    print(f"Executing: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print(res.stdout)
    if res.stderr:
        print("STDERR:", res.stderr)

    if res.returncode != 0:
        print("Validation FAILED!")
        sys.exit(1)

    print("IEC 61131-3 Syntax & Parity Validation: PASSED with 0 errors!")

    # Format JSON dataset record
    user_prompt = (
        "Generate an ultra-dense, mathematically complete, production-grade IEC 61131-3 Structured Text "
        "FUNCTION_BLOCK FB_Automotive_Powertrain_TransmissionEOL_SpinTest15kRPM for automated commercial automotive "
        "transmission and EV e-axle high-speed end-of-line dynamic spin testing.\n\n"
        "System Specifications:\n"
        "- Domain: Automotive & Commercial Vehicles (Powertrain & Transmission End-of-Line Testing)\n"
        "- System: Automated Automotive Dual-Clutch Transmission (DCT) / EV E-Axle High-Speed End-of-Line Dynamic Spin Test Stand "
        "(15,000 rpm, Dual 250 kW High-Speed Regenerative Load Dynamometers) with Dynamic Shift Fork Synchronizer Engagement "
        "Force Observer (F_sync = mu * F_act), Real-Time High-Frequency Piezoelectric Torsional Vibration Accelerometers "
        "(High-speed order tracking 1st through 8th harmonic gear tooth meshing), Oil Temperature Closed-Loop Conditioning Circuit "
        "(+/- 0.5 C stability), Dynamic Park Lock Solenoid Pawl Ratchet Engagement & Holding Force Testing, and SIF Category 4 PL e "
        "High-Speed Shroud Containment Interlocks.\n"
        "- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.\n"
        "- All variables, matrices, observers, PackML states, alarms, and safety interlocks must be fully written out with zero truncation."
    )

    assistant_response = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_response}
        ]
    }

    # Ensure output directory exists
    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)

    agent_id = uuid.uuid4().hex[:8]
    json_path = out_dir / f"agent_{agent_id}.json"

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Successfully saved final dataset record to: {json_path}")
    print(f"File size: {json_path.stat().st_size:,} bytes")
    print(f"Structured Text payload length: {total_chars:,} characters")

if __name__ == "__main__":
    main()
