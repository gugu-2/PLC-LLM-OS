# scratch/smt_pnp_turret/package_dataset.py
"""
Packages the finalized FB_Electronics_SMT_PickAndPlace_HighSpeedTurret Structured Text
into a JSON dataset record under data/swarm_raw/agent_<uuid>.json and validates it.
"""

import os
import sys
import json
import uuid
from pathlib import Path

# Add workspace to path
sys.path.insert(0, str(Path(".").resolve()))
from validate_iec import check_parity, validate_json_file

def package():
    st_path = Path("scratch/smt_pnp_turret/FB_Electronics_SMT_PickAndPlace_HighSpeedTurret.st")
    if not st_path.exists():
        print(f"Error: ST file {st_path} does not exist.")
        sys.exit(1)

    st_code = st_path.read_text(encoding="utf-8").strip()
    char_count = len(st_code)
    print(f"Loaded ST code: {char_count:,d} characters")

    user_prompt = (
        "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience "
        "in industrial PLC engineering and ultra-high-speed surface mount technology automation.\n\n"
        "### MANDATE & SPECIFICATION:\n"
        "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:\n"
        "- **Commercial Domain**: Electronics & Semiconductor Packaging (120,000 CPH High-Speed SMT Pick-and-Place)\n"
        "- **Target Asset**: Dual-Beam 16-Nozzle Rotary Turret High-Speed SMT Pick-and-Place Machine (120,000 CPH, Real-Time Component "
        "Vision Centering & Coplanarity Laser Inspection, Linear Motor Gantry Multi-Axis Trajectory Profiling, Individual Nozzle "
        "Vacuum/Blow-Off Micro-Valves with Component Tombstone & Misalignment Detection, Intelligent Feeder Bank Communication, "
        "and ISO 13849-1 Cat 4 PL e Interlocks).\n"
        "- **Target Function Block**: `FB_Electronics_SMT_PickAndPlace_HighSpeedTurret`\n"
        "- **Output Target**: 350,000 to 480,000 characters (representing 80,000 to 100,000 tokens) of pristine, un-truncated, "
        "mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).\n\n"
        "### ARCHITECTURAL RULES:\n"
        "1. TRIPLE backticks with `iec-st`: ```iec-st\n"
        "2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.\n"
        "3. First line: `FUNCTION_BLOCK FB_Electronics_SMT_PickAndPlace_HighSpeedTurret`, Last line: `END_FUNCTION_BLOCK`.\n"
        "4. Embed bracketed engineering physical units across declarations and comments ([um], [mm], [mm/s], [m/s2], [mbar], [deg], [cph], [ms], [%], [N]).\n"
        "5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices (A, B, C, D, L_obs), unrolled receding-horizon MPC (N=8), "
        "2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-board SPC C_pk buffers."
    )

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "domain": "electronics_semiconductor",
        "subdomain": "high_speed_smt_pick_and_place",
        "system": "FB_Electronics_SMT_PickAndPlace_HighSpeedTurret",
        "char_count": char_count,
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    raw_dir = Path("data/swarm_raw")
    raw_dir.mkdir(parents=True, exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    json_path = raw_dir / f"agent_{agent_id}.json"

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset to: {json_path}")
    print(f"File size: {json_path.stat().st_size:,d} bytes")

    # Validate JSON file
    print("\nValidating JSON file with validate_iec.py:")
    json_errors = validate_json_file(json_path, min_chars=350000, max_chars=480000)
    if json_errors:
        print("VALIDATION ERRORS:")
        for err in json_errors:
            print(f"  - {err}")
        sys.exit(1)
    else:
        print("SUCCESS: JSON file validation PASSED with 0 errors!")

    return json_path, agent_id

if __name__ == "__main__":
    package()
