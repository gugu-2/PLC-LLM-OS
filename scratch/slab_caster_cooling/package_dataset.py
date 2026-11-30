# scratch/slab_caster_cooling/package_dataset.py
"""
Packages the assembled Function Block into data/swarm_raw/agent_<uuid>.json
and validates with validate_iec.py.
"""

import sys
import os
import json
import uuid
import subprocess

# Ensure directory is on python path
dir_path = os.path.dirname(os.path.abspath(__file__))
if dir_path not in sys.path:
    sys.path.insert(0, dir_path)

from gen_assemble import assemble_all, verify_code

USER_PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and continuous metallurgical casting automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Heavy Metallurgy & Continuous Steel Casting (Continuous Slab Caster Secondary Cooling & Dynamic Solidification)
- **Target Asset**: Heavy Continuous Slab Caster Secondary Spray Cooling & Dynamic Solidification System (14-Zone Multi-Strand Air-Mist Dynamic Water Spray Distribution with Real-Time Dynamic 2D Enthalpy Solidification Observer tracking Crater End / Final Solidification Point, Dynamic Soft Reduction Hydraulic Segment Gap Control with High-Precision LVDT Position Feedback, Roller Segment Bearing Temperature & Spray Nozzle Clogging Acoustic Detection, Strand Speed Auto-Throttling, and Cat 4 PL e Interlocks).
- **Target Function Block**: `FB_Metallurgy_ContinuousCaster_SecondaryCooling_DynamicSolidification`
- **Output Requirements**:
  1. Work in dedicated scratch directory `scratch/slab_caster_cooling/`.
  2. Write modular Python builder scripts (e.g., `gen_p0_declarations.py`, `gen_p1_tmr.py`, `gen_p2_statespace.py`, `gen_p3_mpc.py`, `gen_p4_fsm.py`, `gen_p5_alarms.py`, `gen_assemble.py`).
  3. Synthesize the complete IEC 61131-3 Structured Text Function Block.
  4. CRITICAL TOKEN TARGET: Final ST code character count MUST be strictly between **350,000 and 480,000 characters** (representing 80,000 to 100,000 tokens). Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).
  5. Exact Parity Rules: First line `FUNCTION_BLOCK FB_Metallurgy_ContinuousCaster_SecondaryCooling_DynamicSolidification`, last line `END_FUNCTION_BLOCK`. Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
  6. Package into `data/swarm_raw/agent_<uuid>.json` containing `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
  7. Validate the output file using `python validate_iec.py data/swarm_raw/agent_<uuid>.json --min-chars 350000 --max-chars 480000`.
  8. Report back with the generated JSON file path, exact ST character count, line count, parity check, and validation results."""

def main():
    print("Assembling IEC 61131-3 Structured Text code...")
    st_code = assemble_all().strip()
    verify_code(st_code)

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"

    print(f"Writing dataset to {output_filename}...")
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    file_size_bytes = os.path.getsize(output_filename)
    print(f"File created successfully: {output_filename} ({file_size_bytes:,} bytes)")

    print(f"\nValidating with validate_iec.py...")
    cmd = [sys.executable, "validate_iec.py", output_filename, "--min-chars", "350000", "--max-chars", "480000"]
    result = subprocess.run(cmd, capture_output=True, text=True)
    print("Validator stdout:")
    print(result.stdout)
    if result.stderr:
        print("Validator stderr:")
        print(result.stderr)

    if result.returncode != 0:
        print(f"Validation FAILED with returncode {result.returncode}")
        sys.exit(result.returncode)
    else:
        print(">>> VALIDATION PASSED WITH 0 ERRORS! <<<")
        print(f"OUTPUT_FILE={output_filename}")
        print(f"CHAR_COUNT={len(st_code)}")
        print(f"LINE_COUNT={len(st_code.splitlines())}")

if __name__ == "__main__":
    main()
