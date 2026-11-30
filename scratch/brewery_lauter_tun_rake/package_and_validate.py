# scratch/brewery_lauter_tun_rake/package_and_validate.py
import json
import uuid
import subprocess
import sys
from pathlib import Path

PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and commercial brewery brewhouse automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Food & Beverage Processing (Commercial Brewhouse 12-Meter Lauter Tun)
- **Target Asset**: Heavy Industrial Commercial Brewhouse 12-Meter Diameter Lauter Tun (6-Arm Dynamic Hydraulic Lifting Rake Machine with Variable-Speed Profile Cutting & Grain Fluffing, 18 Multi-Zone Wort Runoff Manifolds with Differential Pressure dp-Cells & High-Precision In-Line Turbidity Sensors, Dynamic Gravity / VFD Pump Runoff Flow Decoupling to Prevent Mash Bed Compaction, Multi-Tier Rotary Water Sparging Spray Rings with Mass Flow / Temperature PID Cascade, Automatic Spent Grain Dual-Blade Discharge Discharge Plow Sequence, and ISO 13849-1 Cat 4 PL e Safety Interlocks).
- **Target Function Block**: `FB_FoodBev_Brewery_LauterTun_DynamicDifferentialRake`
- **Output Requirements**:
  1. Work in dedicated scratch directory `scratch/brewery_lauter_tun_rake/`.
  2. Write modular Python builder scripts (e.g., `gen_p0_declarations.py`, `gen_p1_tmr.py`, `gen_p2_statespace.py`, `gen_p3_mpc.py`, `gen_p4_fsm.py`, `gen_p5_alarms.py`, `gen_assemble.py`).
  3. Synthesize the complete IEC 61131-3 Structured Text Function Block.
  4. CRITICAL TOKEN TARGET: Final ST code character count MUST be strictly between **350,000 and 480,000 characters** (representing 80,000 to 100,000 tokens). Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`). Every equation, matrix entry, PackML transition, alarm, and bit-packed telemetry word must be 100% written out.
  5. Exact Parity Rules: First line `FUNCTION_BLOCK FB_FoodBev_Brewery_LauterTun_DynamicDifferentialRake`, last line `END_FUNCTION_BLOCK`. Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
  6. Package into `data/swarm_raw/agent_<uuid>.json` containing `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
  7. Validate the output file using `python validate_iec.py data/swarm_raw/agent_<uuid>.json --min-chars 350000 --max-chars 480000`.
  8. Report back with the generated JSON file path, exact ST character count, line count, parity check, and validation results."""

def main():
    root = Path(__file__).resolve().parents[2]
    st_path = Path(__file__).resolve().parent / "FB_FoodBev_Brewery_LauterTun_DynamicDifferentialRake.st"
    st_code = st_path.read_text(encoding="utf-8").strip()

    assistant_content = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": PROMPT},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    out_dir = root / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    st_len = len(st_code)
    st_lines = len(st_code.splitlines())

    print(f"Saved JSON dataset to: {out_file}")
    print(f"Raw ST char count    : {st_len:,}")
    print(f"Raw ST line count    : {st_lines:,}")
    print(f"Assistant char count : {len(assistant_content):,}")

    # Validate using validate_iec.py
    cmd = [
        sys.executable,
        str(root / "validate_iec.py"),
        str(out_file),
        "--min-chars", "350000",
        "--max-chars", "480000"
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("Validator output:")
    print(res.stdout)
    if res.stderr:
        print("Validator stderr:")
        print(res.stderr)

    if res.returncode != 0:
        print(f"VALIDATION FAILED with code {res.returncode}")
        sys.exit(res.returncode)
    else:
        print("VALIDATION PASSED SUCCESSFULLY!")

if __name__ == "__main__":
    main()
