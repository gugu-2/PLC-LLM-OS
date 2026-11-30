"""
build_and_package.py
Assembles FB_Semiconductor_WaferProber_PrecisionThermoChuck.st from all 7
modular generators, checks character target [350,000 .. 480,000], validates
with validate_iec.py, and packages into data/swarm_raw/agent_<uuid>.json.
"""

import json
import os
import sys
import uuid
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parents[2]
SCRATCH_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRATCH_DIR))
sys.path.insert(0, str(ROOT_DIR))

import mod_01_vars
import mod_02_tmr
import mod_03_statespace
import mod_04_mpc
import mod_05_fsm
import mod_06_alarms
import mod_07_safety_telemetry
import validate_iec

USER_PROMPT = (
    "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair "
    "with 75+ years of domain experience in industrial PLC engineering and semiconductor "
    "automated wafer test equipment.\n\n"
    "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text "
    "`FUNCTION_BLOCK FB_Semiconductor_WaferProber_PrecisionThermoChuck` for a 300mm Automated "
    "Semiconductor Wafer Prober with Ultra-Precision Hexapod Micro-Stepping Stage & Thermal Chuck "
    "(-40 deg C to +150 deg C Peltier PID Regulation, High-Precision Linear Encoders with < 0.2 um "
    "Stage Repeatability, Piezo Multi-Axis Z-Overdrive Contact Force Load Cells, Machine Vision "
    "Wafer Micro-Alignment & Needle Scrub Mark Verification, Vacuum Chuck Zone Control with "
    "Multi-Channel Differential Pressure Transducers, and ISO 14644-1 Class 1 Cleanroom Flow Interlocks).\n\n"
    "Include complete 8x8 discrete State-Space matrices (A, B, Ew, C, D, L), unrolled receding-horizon "
    "MPC (N=8) via Projected Gradient Descent (PGD), 2oo3 TMR sensor voting across 6 critical triads "
    "with discrepancy timers and bumpless degradation, 17-state PackML FSM with a 24-step wafer probing "
    "sub-sequencer, ANSI/ISA-18.2 24-tag x 4-tier alarm matrix with deadband hysteresis, ISO 13849-1 "
    "Category 4 PL e dual-channel safety interlocks, and 32-bit bit-packed telemetry with rolling "
    "50-wafer SPC Cpk buffers."
)

def main():
    parts = [
        ("mod_01_vars", mod_01_vars.generate_vars()),
        ("mod_02_tmr", mod_02_tmr.generate_phase1_tmr()),
        ("mod_03_statespace", mod_03_statespace.generate_phase2_statespace()),
        ("mod_04_mpc", mod_04_mpc.generate_phase3_mpc()),
        ("mod_05_fsm", mod_05_fsm.generate_phase4_fsm()),
        ("mod_06_alarms", mod_06_alarms.generate_phase5_alarms()),
        ("mod_07_safety_telemetry", mod_07_safety_telemetry.generate_phase6_7_safety_telemetry()),
    ]

    for name, txt in parts:
        print(f"  {name:24s}: {len(txt):8,} chars")

    full_st = "\n".join(txt for _, txt in parts)
    total_chars = len(full_st)
    print(f"  {'TOTAL ST':24s}: {total_chars:8,} chars")

    st_path = SCRATCH_DIR / "FB_Semiconductor_WaferProber_PrecisionThermoChuck.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Wrote raw ST to: {st_path}")

    parity_res = validate_iec.check_parity(full_st, min_chars=350_000, max_chars=480_000)
    print("ST Parity Check:", json.dumps(parity_res, indent=2))
    if parity_res["verdict"] != "PASS" or parity_res["warnings"]:
        print("Exiting without packaging due to parity/length check.")
        sys.exit(1)

    if "--package" in sys.argv:
        out_dir = ROOT_DIR / "data" / "swarm_raw"
        out_dir.mkdir(parents=True, exist_ok=True)
        out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
        assistant_content = f"```iec-st\n{full_st}\n```"
        record = {
            "messages": [
                {"role": "user", "content": USER_PROMPT},
                {"role": "assistant", "content": assistant_content}
            ]
        }
        with open(out_file, "w", encoding="utf-8") as f:
            json.dump(record, f, ensure_ascii=False)
        print(f"Packaged JSON to: {out_file}")
        errs = validate_iec.validate_json_file(out_file, min_chars=350_000, max_chars=480_000)
        if errs:
            print("JSON Validation Errors:", errs)
            sys.exit(1)
        print("JSON Validation: PASSED!")

if __name__ == "__main__":
    main()
