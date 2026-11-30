#!/usr/bin/env python3
"""
assemble_and_validate.py — Assembles all 7 modules into the complete IEC 61131-3
Structured Text Function Block, validates parity and character gates, and saves
the isolated JSON dataset to data/swarm_raw/agent_<uuid>.json.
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
    "in industrial PLC engineering and electric vehicle battery cell-to-pack laser welding automation.\n\n"
    "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text Function Block "
    "(`FB_Automotive_Battery_CellToPack_LaserWelding_OCT`) for an Automotive & Commercial Vehicles EV Battery Cell-to-Pack (CTP) "
    "High-Speed Laser Busbar Welding Cell:\n"
    "- 8 kW Multi-Beam Core/Ring Fiber Laser with 1070 nm Center Wavelength and Optical Back-Reflection Protection\n"
    "- In-Process Real-Time Coaxial Optical Coherence Tomography (OCT) Keyhole Vapor Capillary Depth Profiler (< 10 um resolution)\n"
    "- Multi-Channel Coaxial Melt Pool High-Speed IR Pyrometer & UV/Vis Plasma Plume Emission Photodiode\n"
    "- Pneumatic Individual Cell Terminal Clamping Fixture with 2oo3 TMR LVDT Clamping Force, OCT Depth, Pyrometer & Pressure Voting, "
    "Discrepancy Timers & Bumpless Degradation\n"
    "- First-Principles Laser-Material Cyber-Physical Observer using 8x8 Discrete State-Space Matrices (A, B, C, D) and Luenberger Gain L\n"
    "- Unrolled N=8 Receding-Horizon Model Predictive Control (MPC) with Adjoint Sensitivity Backpropagation, Projected Gradient Descent (PGD), "
    "Box Constraints & Actuator Slew-Rate Limits\n"
    "- High-Speed 3-Axis Galvanometer Scanner Vector & Figure-8 Wobble Interpolation with Cover-Glass Thermal Lensing Z-Focus Compensation\n"
    "- 17-State Deterministic OMAC PackML Finite State Machine with 16-Recipe Busbar Material Matrix & 48-Tab CTP Array Sequencer\n"
    "- ANSI/ISA-18.2 Multi-Tier Process Alarms (HH, H, L, LL) with Deadband Hysteresis, Debounce Timers, Shelving & Priority Escalation\n"
    "- ISO 13849-1 Cat 4 PL e Dual-Channel Laser Safety Enclosure Interlocks (E-Stop, OSSD Door, Beam Shutter, Contactor EDM, HEPA Fume dP, Chiller)\n"
    "- Rolling 50-Pack SPC Cpk Buffers & 32-Bit Bit-Packed Industrial Telemetry DWORD Registers."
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

    st_out_path = Path(__file__).resolve().parent / "FB_Automotive_Battery_CellToPack_LaserWelding_OCT.st"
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
    json_out_path = swarm_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(json_out_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset: {json_out_path} ({json_out_path.stat().st_size:,} bytes)")
    json_errs = validate_json_file(json_out_path, min_chars=350_000, max_chars=480_000)
    if json_errs:
        print("JSON Validation Errors:", json_errs)
        return 1

    print(f"SUCCESS: {json_out_path.name} passed all parity and gate checks.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
