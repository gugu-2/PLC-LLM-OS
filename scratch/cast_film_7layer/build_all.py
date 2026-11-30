# -*- coding: utf-8 -*-
"""
build_all.py — Assembles FB_Plastics_CastFilm_7Layer_AutomaticDieBolt,
validates with validate_iec.py, and packages into data/swarm_raw/agent_<uuid>.json.
"""

import sys
import json
import uuid
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(ROOT_DIR))

from p1_vars import generate_p1_vars
from p2_tmr import generate_p2_tmr
from p3_observer import generate_p3_observer
from p4_mpc_diebolt import generate_p4_mpc_diebolt
from p5_packml import generate_p5_packml
from p6_alarms import generate_p6_alarms
from p7_safety import generate_p7_safety
from p8_telemetry_spc import generate_p8_telemetry_spc
from validate_iec import check_parity

USER_PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and flexible packaging cast film extrusion automation.

YOUR SOLE MISSION:
Synthesize an ultra-dense, mathematically complete, production-grade IEC 61131-3 Function Block dataset for Plastics & Polymer Processing (7-Layer High-Speed Barrier Cast Film Extrusion Line with Automatic Die Bolt Control):
`FB_Plastics_CastFilm_7Layer_AutomaticDieBolt`

TARGET ASSET & PROCESS SCOPE:
- 7 Direct-Drive Co-Extruders (A..G: Sealant, Tie, PA6, Core EVOH-32, PA6, Tie, Outer Skin) with gear-pump metering and screw suction pressure cascades
- Feedblock Co-Extrusion Layer Distribution & Arrhenius-Cross melt rheology estimation
- 2,800 [mm] Automatic Die Lip with 64 Thermal Expanding Die Bolts (B01..B64) for Cross-Direction (CD) gauge regulation with 5-point thermal cross-coupling decoupling and zero-mean power balancing
- 3-Chamber Negative-Pressure Vacuum Box (< 20 [mbar] differential profiling)
- Water-Cooled Double-Shell Primary Chill Roll with Non-Contact Electrostatic Edge Pinning (0..30 [kV])
- Online Traversing X-Ray / Kr-85 Beta Radiometric Film Thickness Scanner + Multi-Layer IR EVOH Gauge

MANDATORY SPECIFICATIONS:
1. TARGET CODE DENSITY: 350,000 to 480,000 characters (80,000 to 100,000 tokens) of pristine, un-truncated Structured Text.
2. CODE FENCE FORMAT: Enclose strictly inside ```iec-st ... ``` with first line `FUNCTION_BLOCK FB_Plastics_CastFilm_7Layer_AutomaticDieBolt` and last line `END_FUNCTION_BLOCK`.
3. EXACT PARITY: Every IF/CASE/FOR/WHILE and (* *) comment must be 100% balanced.
4. PHYSICAL UNITS: Embed bracketed engineering units ([bar], [deg C], [um], [mm], [m/min], [kg/h], [mbar], [kV], [ms], [%]) throughout declarations and comments.
5. MATHEMATICAL & CONTROL RIGOR:
   - Phase 1: 6-triad 2oo3 TMR sensor voting with discrepancy timers & bumpless degradation
   - Phase 2: Discrete 8x8 state-space Luenberger observer (A, B, C, D, L) & melt rheology
   - Phase 3: Unrolled N=8 receding-horizon MPC (Q, R, P, PGD, slew limits) & 64-bolt CD thermal die lip control
   - Phase 4: 17-state deterministic PackML FSM (States 0..17)
   - Phase 5: ANSI/ISA-18.2 multi-tier alarms with deadband hysteresis & debounce timers
   - Phase 6: ISO 13849-1 Category 4 PL e Safety Instrumented Functions (SIF-01..SIF-06) with EDM, SS1 & STO
   - Phase 7: 32-bit bit-packed telemetry registers, rolling 50-roll SPC Cp/Cpk buffers, specific energy [kWh/kg] & OEE."""

def main():
    parts = [
        ("p1_vars", generate_p1_vars()),
        ("p2_tmr", generate_p2_tmr()),
        ("p3_observer", generate_p3_observer()),
        ("p4_mpc_diebolt", generate_p4_mpc_diebolt()),
        ("p5_packml", generate_p5_packml()),
        ("p6_alarms", generate_p6_alarms()),
        ("p7_safety", generate_p7_safety()),
        ("p8_telemetry_spc", generate_p8_telemetry_spc()),
    ]
    for name, content in parts:
        print(f"  {name:<18}: {len(content):>9,} chars")

    full_st = "\n".join(content.rstrip("\n") for _, content in parts) + "\n"
    print(f"  TOTAL ST LENGTH   : {len(full_st):>9,} chars")

    st_path = Path(__file__).resolve().parent / "FB_Plastics_CastFilm_7Layer_AutomaticDieBolt.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Wrote ST file: {st_path}")

    res = check_parity(full_st, min_chars=350_000, max_chars=480_000)
    print("Parity check:", json.dumps(res, indent=2))
    if res["verdict"] != "PASS" or res["warnings"]:
        print("Check failed or produced warnings!")
        sys.exit(1)

    assistant_content = f"```iec-st\n{full_st.rstrip()}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content},
        ]
    }
    out_dir = ROOT_DIR / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    out_file.write_text(json.dumps(record, ensure_ascii=False), encoding="utf-8")
    print(f"Saved JSON dataset to: {out_file}")

if __name__ == "__main__":
    main()
