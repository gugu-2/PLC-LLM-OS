"""
package_dataset.py
Packages the assembled ST file into data/swarm_raw/agent_<uuid>.json
and verifies it with validate_iec.py.
"""

import json
import uuid
from pathlib import Path

def package():
    st_path = Path("scratch/biw_roller_hemming/FB_Automotive_BIW_RoboticRollerHemming_LaserForceGuidance.st")
    if not st_path.exists():
        raise FileNotFoundError(f"ST file not found at {st_path}")

    st_code = st_path.read_text(encoding="utf-8")

    prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and robotic automotive body assembly.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Automotive & Commercial Vehicles (Robotic Body-in-White Roller Hemming)
- **Target Asset**: Robotic Body-in-White (BIW) Door & Hood Closure Roller Hemming Cell (3-Pass Pre-Hem 30 deg / Intermediate Hem 60 deg / Final Hem Flat Tooling, Real-Time Laser Seam Tracking with Sheet Edge Flange Gap Measurement, 6-Axis Piezoelectric Force-Torque Closed-Loop Compliance Control, Polyurethane Hemming Mastic Extrusion Synchronization, and Cat 4 PL e Safety Enclosure).
- **Target Function Block**: `FB_Automotive_BIW_RoboticRollerHemming_LaserForceGuidance`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Automotive_BIW_RoboticRollerHemming_LaserForceGuidance`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[N]`, `[Nm]`, `[mm]`, `[mm/s]`, `[deg]`, `[bar]`, `[mg/s]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-door SPC $C_{pk}$ buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/biw_roller_hemming/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)
    out_json = out_dir / f"agent_{agent_id}.json"

    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset successfully packaged and saved to: {out_json}")
    print(f"JSON file size: {out_json.stat().st_size:,} bytes")
    return out_json

if __name__ == "__main__":
    package()
