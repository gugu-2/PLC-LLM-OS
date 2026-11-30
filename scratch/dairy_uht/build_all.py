"""Assembler & Validator for FB_FoodBev_Dairy_UHT_DirectSteamInfusion."""
import json
import subprocess
import sys
import uuid
from pathlib import Path

from p1_vars import generate_p1_vars
from p2_tmr import generate_p2_tmr
from p3_observer import generate_p3_observer
from p4_mpc import generate_p4_mpc
from p5_packml import generate_p5_packml
from p6_alarms import generate_p6_alarms
from p7_safety import generate_p7_safety
from p8_telemetry import generate_p8_telemetry


def main():
    root = Path(__file__).resolve().parents[2]
    out_dir = Path(__file__).resolve().parent
    parts = [
        ("p1_vars", generate_p1_vars()),
        ("p2_tmr", generate_p2_tmr()),
        ("p3_observer", generate_p3_observer()),
        ("p4_mpc", generate_p4_mpc()),
        ("p5_packml", generate_p5_packml()),
        ("p6_alarms", generate_p6_alarms()),
        ("p7_safety", generate_p7_safety()),
        ("p8_telemetry", generate_p8_telemetry()),
    ]
    for name, text in parts:
        print(f"  {name:15s}: {len(text):>8,d} chars | {len(text.splitlines()):>5,d} lines")

    full_st = "\n".join(text for _, text in parts)
    st_path = out_dir / "FB_FoodBev_Dairy_UHT_DirectSteamInfusion.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Total assembled ST: {len(full_st):,d} chars -> {st_path}")

    # Run validate_iec.py on .st
    cmd_st = [
        sys.executable,
        str(root / "validate_iec.py"),
        str(st_path),
        "--min-chars", "350000",
        "--max-chars", "480000",
    ]
    res = subprocess.run(cmd_st, capture_output=True, text=True)
    print(res.stdout)
    if res.returncode != 0:
        print(res.stderr)
        sys.exit(res.returncode)

    # Package JSON
    prompt = (
        "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years "
        "of domain experience in industrial PLC engineering and dairy aseptic UHT processing automation.\n\n"
        "### MANDATE & SPECIFICATION:\n"
        "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:\n"
        "- **Commercial Domain**: Food & Beverage Processing (Ultra-High Temperature Aseptic Dairy Tubular Sterilizer)\n"
        "- **Target Asset**: Multi-Stage Aseptic Dairy UHT Tubular Heat Exchanger & Direct Steam Infusion (DSI) Sterilizer "
        "(15,000 L/h, Pre-Heating Regenerative Stage to 85 °C, Ultra-Fast Direct Steam Infusion Chamber to 142 °C with "
        "4-Second Holding Tube, Flash Vacuum Deaerator Cooling Vessel at 80 kPa Vacuum, High-Pressure 2-Stage Aseptic "
        "Homogenizer at 250 bar, Clean-in-Place CIP / Steam-in-Place SIP Caustic/Acid Sanitization Loop, and ISO 13849-1 "
        "Cat 4 PL e Steam Diverter Valve Interlocks).\n"
        "- **Target Function Block**: `FB_FoodBev_Dairy_UHT_DirectSteamInfusion`\n"
        "- **Output Target**: 350,000 to 480,000 characters of pristine, un-truncated, mathematically complete IEC 61131-3 "
        "Structured Text with 8x8 discrete State-Space matrices (A, B, C, D), unrolled receding-horizon MPC (N=8), "
        "2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and "
        "32-bit telemetry with rolling 50-batch SPC Cpk buffers."
    )
    code_fenced = f"```iec-st\n{full_st}\n```"
    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": code_fenced},
        ]
    }
    swarm_dir = root / "data" / "swarm_raw"
    swarm_dir.mkdir(parents=True, exist_ok=True)
    json_path = swarm_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)
    print(f"Saved JSON dataset -> {json_path}")

    cmd_json = [
        sys.executable,
        str(root / "validate_iec.py"),
        str(json_path),
        "--min-chars", "350000",
        "--max-chars", "480000",
    ]
    res2 = subprocess.run(cmd_json, capture_output=True, text=True)
    print(res2.stdout)
    if res2.returncode != 0:
        print(res2.stderr)
        sys.exit(res2.returncode)


if __name__ == "__main__":
    main()
