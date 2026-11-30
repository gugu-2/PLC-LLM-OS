"""
Package validated IEC 61131-3 ST code into data/swarm_raw/agent_<uuid>.json
"""
import json
import uuid
from pathlib import Path

PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and polymer container thermoforming automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Plastics & Polymer Processing (3-Station High-Speed Rotary Thermoforming Machine)
- **Target Asset**: 3-Station High-Speed Continuous Rotary Sheet Thermoforming Machine for Food Packaging (100 Cycles/min, Station 1: Ceramic Infrared Sheet Pre-Heating Array with 64 Independent Pyrometer Zones, Station 2: Servo-Electric Plug Assist & 6-bar Compressed Air Vacuum Forming Press with 350 kN Toggle Clamping, Station 3: In-Line Rotary Steel-Rule Trim Press with Dynamic Stacking Robot, and ISO 13849-1 Cat 4 PL e Safety Perimeter Guarding).
- **Target Function Block**: `FB_Plastics_Thermoforming_3Station_RotaryMold`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```iec-st
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Plastics_Thermoforming_3Station_RotaryMold`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[bar]`, `[deg C]`, `[kN]`, `[mm]`, `[mm/s]`, `[mbar]`, `[cycles/min]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices (A, B, C, D), unrolled receding-horizon MPC (N=8), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-cycle SPC C_pk buffers."""


def main():
    st_path = Path("scratch/thermoforming_3station/FB_Plastics_Thermoforming_3Station_RotaryMold.st")
    st_code = st_path.read_text(encoding="utf-8")
    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": PROMPT},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with out_file.open("w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset: {out_file}")
    print(f"ST Code chars     : {len(st_code):,d}")
    print(f"JSON file bytes   : {out_file.stat().st_size:,d}")


if __name__ == "__main__":
    main()
