#!/usr/bin/env python3
"""
save_aseptic_bottling_dataset.py — Packages and validates the FB_FoodBev_AsepticBottling_RotaryCarouselSterilization dataset
"""

import os
import sys
import json
import uuid
import re
from pathlib import Path

# Add project root to sys.path
sys.path.insert(0, str(Path(__file__).parent.parent))
from scripts.build_full_aseptic_bottling import build_code
from validate_iec import check_parity, validate_json_file

user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: Food & Beverage Processing
- Specific System: High-Speed (48,000 bph) Continuous Rotary Aseptic Beverage Bottling Carousel with VHP Sterilization & Electromagnetic Flow Dosing
- Target Function Block: `FB_FoodBev_AsepticBottling_RotaryCarouselSterilization`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 4x4 Discrete State-Space Matrices (A, B, C, D) for rotary carousel electronic cam synchronization, sterile positive overpressure air barrier (+50 Pa), and liquid dosing valve trajectory: x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon MPC quadratic cost approximation for bottle fill level meniscus stabilization and flow velocity dampening.
   - 2oo3 Triple Modular Redundancy (TMR) voting logic on sterile chamber pressure and filling header temperature sensors with discrepancy timers.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 2.0 Pa / 1.0 deg C deadband hysteresis).
   - 14-stage PackML FSM (CIP_CAUSTIC, CIP_ACID, SIP_STEAM, VHP_STERILIZE, HEPA_PRESSURIZE, CAROUSEL_RAMP, BOTTLE_INSPECTION, DOSING_FAST, DOSING_TRICKLE, CAPPING, REJECT, etc.).
2. **SI Physical Units**:
   - Bracketed engineering units on all analog variables: `[bar]`, `[Pa]`, `[deg C]`, `[ml]`, `[l/h]`, `[bph]`, `[mS/cm]`, `[rpm]`, `[ms]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;.
   - First line: `FUNCTION_BLOCK FB_FoodBev_AsepticBottling_RotaryCarouselSterilization`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 75,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

def main():
    print("Building IEC 61131-3 Structured Text Block...")
    raw_code = build_code().strip()
    assistant_content = f"```iec-st\n{raw_code}\n```"

    # Pre-validation on raw code
    print(f"Assistant Content Length: {len(assistant_content):,} characters")
    parity_result = check_parity(raw_code, min_chars=45000)
    print(f"Parity Verdict: {parity_result['verdict']}")
    print(f"Errors: {parity_result['errors']}")
    print(f"Warnings: {parity_result['warnings']}")
    print(f"Counts: {parity_result['counts']}")

    if parity_result['verdict'] != 'PASS':
        print("ERROR: Parity checks failed on raw code!")
        sys.exit(1)

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    agent_uuid = uuid.uuid4().hex[:8]
    output_path = Path("data") / "swarm_raw" / f"agent_{agent_uuid}.json"
    output_path.parent.mkdir(parents=True, exist_ok=True)

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSaved record to: {output_path}")

    # Validate json file using validate_json_file
    json_errors = validate_json_file(output_path, min_chars=45000)
    if json_errors:
        print(f"ERROR: validate_json_file returned errors: {json_errors}")
        sys.exit(1)
    else:
        print("SUCCESS: JSON file passed validate_iec.py with 0 errors!")

    return str(output_path), len(assistant_content), parity_result

if __name__ == "__main__":
    out_file, length, res = main()
    print(f"\nFINAL VERIFICATION SUMMARY:")
    print(f"File: {out_file}")
    print(f"Characters: {length:,}")
    print(f"Status: VALIDATED (0 errors)")
