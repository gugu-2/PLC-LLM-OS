"""
gen_assemble.py
Assembles all modular ST builders into FB_Electronics_FlipChip_Underfill_Dispenser_Jetting.st,
verifies character count (350,000 - 480,000), runs validate_iec.py on the .st file,
packages into data/swarm_raw/agent_<uuid>.json, and runs validate_iec.py on the JSON.
"""

import json
import uuid
import subprocess
import sys
from pathlib import Path

from gen_p1_vars import generate_p1_vars
from gen_p2_tmr import generate_p2_tmr
from gen_p3_statespace import generate_p3_statespace
from gen_p4_mpc import generate_p4_mpc
from gen_p5_fsm import generate_p5_fsm
from gen_p6_alarms import generate_p6_alarms
from gen_p7_safety import generate_p7_safety

def main():
    parts = [
        generate_p1_vars(),
        generate_p2_tmr(),
        generate_p3_statespace(),
        generate_p4_mpc(num_pgd_iters=3),
        generate_p5_fsm(),
        generate_p6_alarms(),
        generate_p7_safety(),
    ]

    full_st = "\n".join(parts)
    char_len = len(full_st)
    line_count = len(full_st.splitlines())
    print(f"Assembled ST length: {char_len:,} chars | {line_count:,} lines")

    out_dir = Path("scratch/flipchip_underfill")
    st_path = out_dir / "FB_Electronics_FlipChip_Underfill_Dispenser_Jetting.st"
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
        "of domain experience in industrial PLC engineering and advanced semiconductor packaging underfill dispensing automation.\n\n"
        "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:\n"
        "- Commercial Domain: Electronics & Semiconductor Packaging (Flip-Chip Underfill & Capillary Dispensing Cell)\n"
        "- Target Asset: High-Speed Automated Flip-Chip Underfill & Capillary Dispensing Cell (High-Frequency Piezoelectric "
        "Jetting Valve operating up to 500 Hz, Dynamic Multi-Zone Vacuum Substrate Chuck Pre-Heating at 80 deg C with "
        "Closed-Loop Platinum RTD Observers, Dual-Camera Machine Vision for Sub-Pixel Die Edge & Fiducial Alignment, "
        "Non-Contact Laser Displacement Surface Height Profilometer, Viscosity Thermal Compensation Observer for "
        "Non-Newtonian Epoxy Resins, Real-Time Weight Scale Dot Calibration, and ISO 13849-1 Cat 4 PL e Interlocks).\n"
        "- Target Function Block: FB_Electronics_FlipChip_Underfill_Dispenser_Jetting\n"
        "- Architectural Requirements: 8x8 discrete State-Space matrices (A, B, C, D), unrolled receding-horizon MPC "
        "(N=8), 2oo3 TMR voting logic across 6 sensor triads, 17-state PackML FSM with 16-substate dispensing cycle, "
        "ANSI/ISA-18.2 24-channel alarm matrix, ISO 13849-1 Cat 4 PL e interlocks, rolling 50-device SPC Cpk buffers, "
        "and 32-bit bit-packed telemetry."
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

    print("ALL VALIDATIONS COMPLETED SUCCESSFULLY!")

if __name__ == "__main__":
    main()
