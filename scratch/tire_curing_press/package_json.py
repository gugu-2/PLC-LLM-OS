"""
Validate, audit, and package FB_Plastics_TireCuring_HydraulicDomePress_Bladder.st
into data/swarm_raw/agent_<uuid>.json.
"""

import json
import sys
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

import validate_iec

ST_PATH = Path(__file__).parent / "FB_Plastics_TireCuring_HydraulicDomePress_Bladder.st"
OUT_DIR = ROOT / "data" / "swarm_raw"

USER_PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and rubber tire manufacturing curing automation.

Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text Function Block (`FB_Plastics_TireCuring_HydraulicDomePress_Bladder`) for a Dual-Cavity Passenger Car Radial (PCR) Tire Hydraulic Dome Vulcanization Curing Press:
- 12,000 kN Hydraulic Dome Clamping Force with 4-corner tie-bar equalization & bayonet lock ring
- Segmented Mold Container with 8-segment radial expansion taper-cam mechanism
- Internal Bladder Shaping Steam (1.5-3.5 bar) & High-Pressure Nitrogen Curing Cycle (24 bar, 200 deg C)
- Non-Isothermal Arrhenius-Isayev Rubber Vulcanization State & Equivalent Cure Units (ECU / t90) Observer across 16 tire cross-section nodes
- Condensate Drain Level Differential Pressure Control & 7-Zone Platen/Dome Thermal PIDs
- 6-Triad 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation
- 8x8 Discrete State-Space Observer (A, B, C, D, L) & Unrolled N=8 Receding-Horizon MPC with Projected Gradient Descent (PGD)
- 17-State ISA-88 PackML Finite State Machine & 16-SubStep Vulcanization Sequencer
- ANSI/ISA-18.2 32-Alarm Matrix with Deadband Hysteresis, Debounce & Priority Escalation
- ISO 13849-1 Category 4 PL e Mechanical Safety Lock Pawls, OSSD Light Curtains & Zero-Energy Lockout
- 32-Bit Bit-Packed Telemetry Registers & 50-Tire Rolling SPC Cpk / Nelson Trend Rules."""


def main():
    st_code = ST_PATH.read_text(encoding="utf-8").strip()
    assert st_code.startswith("FUNCTION_BLOCK FB_Plastics_TireCuring_HydraulicDomePress_Bladder")
    assert st_code.endswith("END_FUNCTION_BLOCK")
    assert "..." not in st_code, "Found forbidden ellipsis '...' in ST code!"
    assert "//" not in st_code, "Found forbidden '//' comment in ST code!"

    res = validate_iec.check_parity(st_code, min_chars=350_000, max_chars=480_000)
    print("ST Parity Audit:", json.dumps(res, indent=2))
    assert res["verdict"] == "PASS" and not res["errors"] and not res["warnings"]

    assistant_content = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_file = OUT_DIR / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset to: {out_file}")
    print(f"ST char count  : {len(st_code):,}")
    print(f"JSON file bytes: {out_file.stat().st_size:,}")


if __name__ == "__main__":
    main()
