#!/usr/bin/env python3
"""Assemble all 8 parts into FB_Automotive_EV_EDU_Dyno_NVH_AcousticTesting,
validate parity & bounds, and save to data/swarm_raw/agent_<uuid>.json.
"""

import json
import sys
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(Path(__file__).resolve().parent))

import validate_iec
from p1_vars import generate_p1_vars
from p2_tmr import generate_p2_tmr
from p3_observer_fft import generate_p3_observer_fft
from p4_mpc import generate_p4_mpc
from p5_packml import generate_p5_packml
from p6_alarms import generate_p6_alarms
from p7_safety import generate_p7_safety
from p8_telemetry import generate_p8_telemetry


USER_PROMPT = (
    "Generate a complete, mathematically rigorous IEC 61131-3 Structured Text "
    "FUNCTION_BLOCK FB_Automotive_EV_EDU_Dyno_NVH_AcousticTesting for an "
    "Automotive EV Electric Drive Unit (EDU) Dyno End-of-Line Multi-Frequency "
    "Acoustic & Vibration NVH Cold Testing Cell (High-Speed Dual-Dynamometer "
    "20,000 rpm Active Torque/Speed Loading, Multi-Channel Accelerometer & Laser "
    "Doppler Vibrometer In-Situ FFT Order Tracking, Planetary Gearset Ghost Order "
    "& Inverter Switching PWM Harmonics Diagnostics, Automated Fluid Fill & Leak "
    "Decay, and ISO 13849-1 Cat 4 PL e Safety Perimeter)."
)


def main() -> None:
    parts = [
        ("p1_vars", generate_p1_vars()),
        ("p2_tmr", generate_p2_tmr()),
        ("p3_observer_fft", generate_p3_observer_fft()),
        ("p4_mpc", generate_p4_mpc()),
        ("p5_packml", generate_p5_packml()),
        ("p6_alarms", generate_p6_alarms()),
        ("p7_safety", generate_p7_safety()),
        ("p8_telemetry", generate_p8_telemetry()),
    ]

    for name, text in parts:
        print(f"  {name:18s}: {len(text):>9,} chars")

    full_st = "\n".join(text for _, text in parts)
    st_path = Path(__file__).resolve().parent / "FB_Automotive_EV_EDU_Dyno_NVH_AcousticTesting.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"\nAssembled ST saved to: {st_path}")
    print(f"Total ST char count : {len(full_st):,}")

    res = validate_iec.check_parity(full_st, min_chars=350_000, max_chars=480_000)
    print(f"Parity Verdict      : {res['verdict']}")
    print(f"Parity Counts       : {json.dumps(res['counts'], indent=2)}")
    if res["warnings"]:
        print(f"Warnings            : {res['warnings']}")
    if res["errors"]:
        print(f"Errors              : {res['errors']}")
        sys.exit(1)

    fenced_code = f"```iec-st\n{full_st}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": fenced_code},
        ]
    }

    out_dir = ROOT / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)
    print(f"Packaged JSON saved : {out_file}")

    # Validate the written JSON file
    json_errs = validate_iec.validate_json_file(out_file, min_chars=350_000, max_chars=480_000)
    if json_errs:
        print(f"JSON Validation Errors: {json_errs}")
        sys.exit(1)
    else:
        print("JSON File Validation PASSED PERFECTLY!")


if __name__ == "__main__":
    main()
