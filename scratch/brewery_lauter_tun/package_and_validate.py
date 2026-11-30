# scratch/brewery_lauter_tun/package_and_validate.py
import json
import uuid
from pathlib import Path

PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and commercial brewery brewhouse automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Food & Beverage Processing (High-Gravity Automated Brewery Lauter Tun)
- **Target Asset**: Commercial Brewery Automated Lauter Tun Wort Clarification & Extraction System (12-Meter Diameter Tun, Multi-Sensor Differential Pressure False Bottom dP Observer, Variable-Height Rotary Cutting Knife & Rake Machine with Hydraulic Lifting Cylinder, Sparging Water Temperature PID Regulation at 78 °C, Turbidity Optical Photometer Closed-Loop Run-Off / Recirculation Vorlauf Valve Cascade, Spent Grain Discharge Plow Handshake, and Cat 4 PL e Vessel Access Interlocks).
- **Target Function Block**: `FB_FoodBev_Brewery_LauterTun_DifferentialPressureDifferentialRake`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_FoodBev_Brewery_LauterTun_DifferentialPressureDifferentialRake`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[mbar]`, `[deg C]`, `[hL/h]`, `[EBC]`, `[mm]`, `[rpm]`, `[deg Plato]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-brew SPC $C_{pk}$ buffers."""

def main():
    root = Path(__file__).resolve().parents[2]
    st_path = Path(__file__).resolve().parent / "FB_FoodBev_Brewery_LauterTun_DifferentialPressureDifferentialRake.st"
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
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset to: {out_file}")
    print(f"Raw ST char count    : {len(st_code):,}")
    print(f"Assistant char count : {len(assistant_content):,}")

if __name__ == "__main__":
    main()
