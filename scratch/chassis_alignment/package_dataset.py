"""package_dataset.py — Package and verify FB_Automotive_Chassis_4WheelLaserAlignment_Dyno into data/swarm_raw/agent_<uuid>.json"""

import json
import re
import uuid
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
import validate_iec

ST_PATH = Path(__file__).parent / "FB_Automotive_Chassis_4WheelLaserAlignment_Dyno.st"
OUT_DIR = ROOT / "data" / "swarm_raw"

USER_PROMPT = (
    "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of "
    "domain experience in industrial PLC engineering and automotive chassis end-of-line alignment automation.\n\n"
    "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text Function Block "
    "(`FB_Automotive_Chassis_4WheelLaserAlignment_Dyno`) for an Automotive & Commercial Vehicles Automated "
    "End-of-Line Vehicle 4-Wheel Geometric Laser Alignment & Dynamic Roll Test Cell:\n"
    "- Multi-Sensor 3D Laser Triangulation Wheel Toe, Camber, Caster, and Thrust Angle Sensing\n"
    "- Dynamic Chassis Skew & Axle Setback Observer using 8x8 Discrete State-Space Matrices (A, B, C, D) and Luenberger Gain L\n"
    "- Electric AC Servo Dual-Axle Roller Dynamometer Speed Synchronization to 120 km/h with Unrolled N=8 Receding-Horizon MPC & Actuator Slew Limits\n"
    "- Pneumatic Wheel Centering & Wheel Clamping Tooling with 2oo3 TMR LVDT/Pressure/Tach/Torque Voting, Discrepancy Timers & Bumpless Degradation\n"
    "- Automatic Robotic Steering Wheel Lock & Torque Sensor Handshake\n"
    "- 17-State Deterministic OMAC PackML Finite State Machine\n"
    "- ANSI/ISA-18.2 Multi-Tier Process Alarms (HH, H, L, LL) with Deadband Hysteresis, Debounce & Chatter Detection\n"
    "- ISO 13849-1 Cat 4 PL e Dual-Channel Safety Perimeter Interlocks (E-Stop, Light Curtains, Pit Gate, Wheel Capture, EDM, STO/SS1)\n"
    "- Rolling 50-Vehicle SPC Cpk Buffers & 32-Bit Bit-Packed Industrial Telemetry DWORDs."
)

def main():
    st_code = ST_PATH.read_text(encoding="utf-8").strip()

    # Structural sanity checks
    open_c = st_code.count("(*")
    close_c = st_code.count("*)")
    assert open_c == close_c, f"Comment imbalance: {open_c} vs {close_c}"
    assert "..." not in st_code, "Ellipsis placeholder found!"
    assert "ELSE IF" not in st_code, "Found 'ELSE IF' instead of 'ELSIF'!"

    parity = validate_iec.check_parity(st_code, min_chars=350000, max_chars=480000)
    print("Raw ST Parity:", json.dumps(parity, indent=2))
    assert parity["verdict"] == "PASS" and not parity["errors"] and not parity["warnings"]

    wrapped_code = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": wrapped_code}
        ]
    }

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_file = OUT_DIR / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    errs = validate_iec.validate_json_file(out_file, min_chars=350000, max_chars=480000)
    assert not errs, f"JSON validation errors: {errs}"

    # Verify JSON round-trip & input/output counts
    loaded = json.loads(out_file.read_text(encoding="utf-8"))
    asst = loaded["messages"][1]["content"]
    var_in_block = re.search(r'VAR_INPUT([\s\S]*?)END_VAR', st_code).group(1)
    var_out_block = re.search(r'VAR_OUTPUT([\s\S]*?)END_VAR', st_code).group(1)
    in_vars = len(re.findall(r'^\s*[a-zA-Z_]\w*\s*:', var_in_block, re.MULTILINE))
    out_vars = len(re.findall(r'^\s*[a-zA-Z_]\w*\s*:', var_out_block, re.MULTILINE))

    print(f"Saved JSON: {out_file}")
    print(f"JSON file size: {out_file.stat().st_size:,} bytes")
    print(f"Raw ST char count: {len(st_code):,} chars")
    print(f"Wrapped assistant content char count: {len(asst):,} chars")
    print(f"VAR_INPUT count: {in_vars} | VAR_OUTPUT count: {out_vars}")

if __name__ == "__main__":
    main()
