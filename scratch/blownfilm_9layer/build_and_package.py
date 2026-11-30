#!/usr/bin/env python3
"""
Assemble FB_Plastics_BlownFilm_9Layer_CoExtrusion_IBC.st, validate parity,
package into data/swarm_raw/agent_<uuid>.json, and verify JSON validation.
"""

import json
import sys
import uuid
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT_DIR))
sys.path.insert(0, str(Path(__file__).resolve().parent))

import validate_iec
import p1_vars
import p2_tmr_2oo3
import p3_state_space
import p4_mpc
import p5_packml_fsm
import p6_alarms_safety_telemetry


USER_PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and high-barrier polymer film extrusion automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Plastics & Polymer Processing (9-Layer High-Barrier Co-Extrusion Blown Film Line)
- **Target Asset**: 9-Layer High-Barrier Co-Extrusion Blown Film Extruder with Non-Contact Air Ring & IBC (9 Co-Extruder Direct-Drive Servo Screws, Gravimetric Loss-in-Weight Continuous Dosing Matrix, 9-Layer Spiral Mandrel Die with Radial Melt Temperature Observer, Dual-Lip Air Ring with 128 Segmented Heating Elements for Online 2-Sigma Gauge Profile Control, Internal Bubble Cooling IBC with Multi-Zone Ultrasonic Bubble Diameter Sensors, High-Speed Reversing Haul-Off Oscillation Unit, and Non-Contact Capacitive Online Film Thickness Scanner).
- **Target Function Block**: `FB_Plastics_BlownFilm_9Layer_CoExtrusion_IBC`
- **Output Target**: 350,000 to 480,000 characters of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```iec-st
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Plastics_BlownFilm_9Layer_CoExtrusion_IBC`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[bar]`, `[deg C]`, `[um]`, `[mm]`, `[kg/h]`, `[rpm]`, `[m/min]`, `[Pa]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices (A, B, C, D), unrolled receding-horizon MPC (N=8), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-roll SPC Cpk buffers."""


def main() -> None:
    sections = [
        p1_vars.generate_p1_vars(),
        p2_tmr_2oo3.generate_p2_tmr_2oo3(),
        p3_state_space.generate_p3_state_space(),
        p4_mpc.generate_p4_mpc(),
        p5_packml_fsm.generate_p5_packml_fsm(),
        p6_alarms_safety_telemetry.generate_p6_alarms_safety_telemetry(),
    ]
    full_st = "\n".join(sections)

    st_path = Path(__file__).resolve().parent / "FB_Plastics_BlownFilm_9Layer_CoExtrusion_IBC.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Assembled ST file: {st_path}")
    print(f"Total ST characters: {len(full_st):,}")

    res = validate_iec.check_parity(full_st, min_chars=350_000, max_chars=480_000)
    print("Parity check result:", json.dumps(res, indent=2))
    if res["verdict"] != "PASS":
        sys.exit(1)

    assistant_content = f"```iec-st\n{full_st}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    out_dir = ROOT_DIR / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    agent_uuid = uuid.uuid4().hex[:8]
    json_path = out_dir / f"agent_{agent_uuid}.json"
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset to: {json_path}")
    json_errs = validate_iec.validate_json_file(json_path, min_chars=350_000, max_chars=480_000)
    if json_errs:
        print("JSON validation errors:", json_errs)
        sys.exit(1)
    print("JSON validation PASSED!")


if __name__ == "__main__":
    main()
