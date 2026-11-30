# scratch/continuous_caster_soft_reduct/package_dataset.py
"""
Packages the finalized FB_Metallurgy_ContinuousCaster_MouldGamma_DynamicSoftReduction Structured Text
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
    st_path = Path("scratch/continuous_caster_soft_reduct/FB_Metallurgy_ContinuousCaster_MouldGamma_DynamicSoftReduction.st")
    if not st_path.exists():
        print(f"Error: ST file {st_path} does not exist.")
        sys.exit(1)

    st_code = st_path.read_text(encoding="utf-8").strip()
    char_count = len(st_code)
    print(f"Loaded ST code: {char_count:,d} characters")

    user_prompt = (
        "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience "
        "in industrial PLC engineering and continuous steel casting metallurgy.\n\n"
        "### MANDATE & SPECIFICATION:\n"
        "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:\n"
        "- **Commercial Domain**: Heavy Metallurgy & Steel Manufacturing (Continuous Billet & Bloom Caster)\n"
        "- **Target Asset**: Multi-Strand Continuous Billet & Bloom Caster (Radioactive Co-60/Cs-137 Gamma Mould Level Control with Stopper Rod / Slide Gate Servo Actuation, "
        "Hydraulic Mould Oscillator with Non-Sinusoidal Waveform Synthesis, In-Mould Electromagnetic Stirring MEMS, "
        "Secondary Spray Water Cooling Dynamic Solidification Tracking, and Hydraulic Dynamic Soft Reduction at Strand Final Solidification Point).\n"
        "- **Target Function Block**: `FB_Metallurgy_ContinuousCaster_MouldGamma_DynamicSoftReduction`\n"
        "- **Output Target**: 350,000 to 480,000 characters (representing 80,000 to 100,000 tokens) of pristine, un-truncated, "
        "mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).\n\n"
        "### ARCHITECTURAL RULES:\n"
        "1. TRIPLE backticks with `iec-st`: ```iec-st\n"
        "2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.\n"
        "3. First line: `FUNCTION_BLOCK FB_Metallurgy_ContinuousCaster_MouldGamma_DynamicSoftReduction`, Last line: `END_FUNCTION_BLOCK`.\n"
        "4. Embed bracketed engineering physical units across declarations and comments ([mm], [m/min], [cps], [cpm], [L/min], [bar], [kN], [deg C], [Gauss], [ms], [%]).\n"
        "5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices (A, B, C, D, L_obs), unrolled receding-horizon MPC (N=8), "
        "12 x 2oo3 TMR voting logic across sensor triads, 17-state PackML FSM with 12 unrolled continuous casting execution sub-phases, "
        "ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-heat SPC C_pk buffers."
    )

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "domain": "heavy_metallurgy",
        "subdomain": "continuous_casting_soft_reduction",
        "system": "FB_Metallurgy_ContinuousCaster_MouldGamma_DynamicSoftReduction",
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
