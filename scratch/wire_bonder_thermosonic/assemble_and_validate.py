"""
assemble_and_validate.py
Assembles all 7 modular ST builders into FB_Electronics_WireBonder_Thermosonic_22WiresPerSec.st,
verifies character count (350,000 - 480,000), runs validate_iec.py on the .st file,
packages into data/swarm_raw/agent_<uuid>.json, and runs validate_iec.py on the JSON.
"""

import json
import uuid
import subprocess
import sys
from pathlib import Path

from p1_vars import generate_p1_vars
from p2_tmr_voting import generate_p2_tmr_voting
from p3_state_space import generate_p3_state_space
from p4_mpc import generate_p4_mpc
from p5_packml_fsm import generate_p5_packml_fsm
from p6_alarms_spc import generate_p6_alarms_spc
from p7_safety_telemetry import generate_p7_safety_telemetry

def main():
    parts = [
        generate_p1_vars(),
        generate_p2_tmr_voting(),
        generate_p3_state_space(),
        generate_p4_mpc(num_pgd_iters=2),
        generate_p5_packml_fsm(),
        generate_p6_alarms_spc(),
        generate_p7_safety_telemetry(),
    ]

    full_st = "\n".join(parts)
    char_len = len(full_st)
    line_count = len(full_st.splitlines())
    print(f"Assembled ST length: {char_len:,} chars | {line_count:,} lines")

    out_dir = Path("scratch/wire_bonder_thermosonic")
    st_path = out_dir / "FB_Electronics_WireBonder_Thermosonic_22WiresPerSec.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Wrote ST file: {st_path}")

    # Validate .st file
    res_st = subprocess.run(
        [sys.executable, "validate_iec.py", str(st_path), "--min-chars", "350000", "--max-chars", "480000"],
        capture_output=True, text=True
    )
    print("--- ST Validation ---")
    print(res_st.stdout)
    if res_st.stderr:
        print(res_st.stderr)
    if res_st.returncode != 0:
        print("ST validation failed!")
        sys.exit(1)

    # Package JSON
    user_prompt = (
        "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years "
        "of domain experience in industrial PLC engineering and semiconductor backend micro-packaging automation.\n\n"
        "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:\n"
        "- Commercial Domain: Electronics & Semiconductor Packaging (Thermosonic High-Speed Gold Wire Bonder)\n"
        "- Target Asset: Ultra-High-Speed Thermosonic Gold Wire Ball Bonder (22 Wires/sec, 60 kHz - 120 kHz Ultrasonic "
        "Transducer Piezo Driver, High-Voltage Electronic Flame-Off EFO Generator for Free-Air-Ball FAB Formation, "
        "3-Axis Voice-Coil Motor Bond Head with < 0.2 um Z-Landing Resolution, Real-Time Piezo Bond Force & Micro-Ball "
        "Deformation Observer, Heated Vacuum Leadframe Indexer Workholder at 220 deg C, and PR Vision Optical Wire Loop "
        "Trajectory Inspection).\n"
        "- Target Function Block: FB_Electronics_WireBonder_Thermosonic_22WiresPerSec\n"
        "- Architectural Requirements: 8x8 discrete State-Space matrices (A, B, C, D), unrolled receding-horizon MPC "
        "(N=8), 2oo3 TMR voting logic across 6 sensor triads, 17-state PackML FSM with 16-substate 22 wires/sec bonding "
        "cycle, ANSI/ISA-18.2 24-channel alarm matrix, ISO 13849-1 Cat 4 PL e interlocks, rolling 50-device SPC Cpk "
        "buffers, and 32-bit telemetry."
    )

    fenced_code = f"```iec-st\n{full_st}\n```"
    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": fenced_code}
        ]
    }

    Path("data/swarm_raw").mkdir(parents=True, exist_ok=True)
    json_filename = f"data/swarm_raw/agent_{uuid.uuid4().hex[:8]}.json"
    with open(json_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)
    print(f"Saved JSON dataset: {json_filename}")

    # Validate JSON file
    res_json = subprocess.run(
        [sys.executable, "validate_iec.py", json_filename, "--min-chars", "350000", "--max-chars", "480000"],
        capture_output=True, text=True
    )
    print("--- JSON Validation ---")
    print(res_json.stdout)
    if res_json.stderr:
        print(res_json.stderr)
    if res_json.returncode != 0:
        print("JSON validation failed!")
        sys.exit(1)

    print("SUCCESS: All validations passed!")

if __name__ == "__main__":
    main()
