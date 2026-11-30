#!/usr/bin/env python3
"""
assemble_and_validate.py — Assembles all 7 modules into the complete IEC 61131-3
Structured Text Function Block FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl,
validates syntax, parity, and character gates via validate_iec.py, and packages the dataset
into data/swarm_raw/agent_<uuid>.json.
"""

import json
import sys
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(Path(__file__).resolve().parent))

import part1_vars
import part2_tmr_voting
import part3_state_space
import part4_mpc_control
import part5_packml_fsm
import part6_alarms_isa18
import part7_safety_telemetry
from validate_iec import check_parity, validate_json_file

USER_PROMPT = (
    "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience "
    "in industrial PLC engineering and electric vehicle battery cell manufacturing automation.\n\n"
    "### MANDATE & SPECIFICATION:\n"
    "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text Function Block "
    "(`FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl`) for an Automotive & Commercial Vehicles High-Speed EV Battery "
    "Pouch Cell Automated Z-Fold Stacking & Continuous Separator Film Dynamic Tension Levelling Machine:\n"
    "- 0.15s High-Speed Dual-Arm Direct-Drive Linear Motor Anode and Cathode Sheet Stacking with Multi-Zone Vacuum Suction End-Effectors and Positive Pressure Blow-Off\n"
    "- Continuous Zigzag Separator Film Dynamic Dancer Roll Tension Balancing with Unwind Reel Servo Torque Regulation and Slew-Rate Limiting\n"
    "- Sub-Millimeter Tri-Axis CCD Line-Scan Vision Alignment Measuring Anode-to-Cathode Foil Overhang Margins and Separator Web Centerline Drift\n"
    "- Multi-Point Cell Temperature Monitoring & High-Frequency (20/40 kHz) Tab Ultrasonic Spot Tacking with Closed-Loop Acoustic Energy and Penetration Height Control\n"
    "- Multi-Point Confocal Optical Laser Triangulation Height Profilers and Compaction Press Bar Piezoelectric Force Load Cells\n"
    "- 2oo3 Triple Modular Redundant (TMR) Voting across 4 Primary Sensor Triads (Tension, Dancer, Press Force, Stack Thickness) with Discrepancy Timers and Bumpless Multi-Tier Degradation\n"
    "- First-Principles Cyber-Physical Observer using 8x8 Discrete State-Space Matrices (A, B, C, D) and Pole-Placement Luenberger Gain Matrix L\n"
    "- Unrolled N=8 Receding-Horizon Model Predictive Control (MPC) with Multi-Pass Rollout, Adjoint Sensitivity Gradient Backpropagation, Projected Gradient Descent (PGD), Box Bounds & Slew Limits\n"
    "- 17-State Deterministic OMAC PackML Finite State Machine with 16-Recipe Battery Pouch Cell Operational Parameter Storage Matrix\n"
    "- ANSI/ISA-18.2 Multi-Tier Process Alarms (HH, H, L, LL) with Deadband Hysteresis, Debounce Qualification Timers, Shelving, and Priority Escalation\n"
    "- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Hardware Interlocks (E-Stop, Optical Light Curtains, Guard Doors, Pneumatic Safety Dump Valves, Servo STO, and Ultrasonic Cutoff EDM)\n"
    "- Rolling 50-Cell Statistical Process Control (SPC) Quality Buffers Computing Process Capability Indices Cp and Cpk, and 32-Bit Bit-Packed Industrial Telemetry Registers."
)


def main() -> int:
    sections = [
        part1_vars.generate_part1(),
        part2_tmr_voting.generate_part2(),
        part3_state_space.generate_part3(),
        part4_mpc_control.generate_part4(),
        part5_packml_fsm.generate_part5(),
        part6_alarms_isa18.generate_part6(),
        part7_safety_telemetry.generate_part7(),
    ]
    st_code = "\n".join(sections).strip()

    st_out_path = Path(__file__).resolve().parent / "FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl.st"
    st_out_path.write_text(st_code, encoding="utf-8")
    print(f"Assembled ST file: {st_out_path} ({len(st_code):,} chars)")

    parity = check_parity(st_code, min_chars=350_000, max_chars=480_000)
    print("Parity Report:", json.dumps(parity, indent=2))
    if parity["verdict"] != "PASS":
        print("ERROR: ST parity check failed!")
        return 1

    assistant_content = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    swarm_dir = ROOT / "data" / "swarm_raw"
    swarm_dir.mkdir(parents=True, exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    json_out_path = swarm_dir / f"agent_{agent_id}.json"
    with open(json_out_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset: {json_out_path} ({json_out_path.stat().st_size:,} bytes)")
    json_errs = validate_json_file(json_out_path, min_chars=350_000, max_chars=480_000)
    if json_errs:
        print("JSON Validation Errors:", json_errs)
        return 1

    print(f"SUCCESS: agent_{agent_id}.json passed all parity and gate checks.")
    print(f"AGENT_FILE={json_out_path.name}")
    print(f"CHAR_COUNT={len(st_code)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
