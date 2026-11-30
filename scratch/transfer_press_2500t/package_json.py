"""
package_json.py
Packages FB_Automotive_Stamping_2500Ton_ServoTransferPress.st into data/swarm_raw/agent_<uuid>.json
and verifies JSON integrity.
"""
import json
import uuid
from pathlib import Path

PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and automotive stamping automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Automotive & Commercial Vehicles (2,500-Ton Heavy Multi-Station Servo Transfer Press Line)
- **Target Asset**: 2,500-Ton (25,000 kN) Multi-Station High-Speed Mechanical Servo Transfer Stamping Press (Eccentric Link Drive with High-Torque AC Servo Motors, Dynamic Electronic Camming Curves for 5 Die Stations, High-Speed Dual-Axis Electronic Transfer Feeder Bars with < 0.1 mm Synchronization, Hydro-Pneumatic Die Cushion with Proportional Servo Pressure Control 400 kN, Tonnage Strain Gauge 2oo3 TMR Monitoring on 4 Corner Uprights, and ISO 13849-1 Cat 4 PL e Dual Safety Valves and Mechanical Locking Wedge Blocks).
- **Target Function Block**: `FB_Automotive_Stamping_2500Ton_ServoTransferPress`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Automotive_Stamping_2500Ton_ServoTransferPress`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[bar]`, `[kN]`, `[mm]`, `[spm]`, `[deg]`, `[deg/s]`, `[kJ]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-stroke SPC $C_{pk}$ buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/transfer_press_2500t/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""

def main():
    st_path = Path(__file__).parent / "FB_Automotive_Stamping_2500Ton_ServoTransferPress.st"
    st_code = st_path.read_text(encoding="utf-8").strip()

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
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"SAVED_JSON={out_file.as_posix()}")
    print(f"ST_CHARS={len(st_code)}")
    print(f"JSON_BYTES={out_file.stat().st_size}")

if __name__ == "__main__":
    main()
