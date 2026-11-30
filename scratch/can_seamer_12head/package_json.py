"""
Packages FB_FoodBev_RotaryCanSeamer_12Head_DoubleSeam.st into data/swarm_raw/agent_<uuid>.json
and prints complete parity audit metrics.
"""
import json
import uuid
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from validate_iec import check_parity

def main():
    st_path = Path(__file__).parent / "FB_FoodBev_RotaryCanSeamer_12Head_DoubleSeam.st"
    st_code = st_path.read_text(encoding="utf-8").strip()

    res = check_parity(st_code, min_chars=350_000, max_chars=480_000)
    print("PARITY AUDIT:", json.dumps(res, indent=2))
    if res["verdict"] != "PASS" or res["warnings"]:
        raise RuntimeError(f"Parity audit failed or had warnings: {res}")

    prompt = (
        "Design and implement an exhaustive, production-grade IEC 61131-3 Structured Text "
        "FUNCTION_BLOCK FB_FoodBev_RotaryCanSeamer_12Head_DoubleSeam for a 12-Head High-Speed "
        "Rotary Beverage Can Seamer (2,000 cans/min rotary spindle turret with electronic "
        "synchronization to the upstream rotary can filler, 1st-operation curled edge forming "
        "and 2nd-operation high-pressure ironing seaming rolls, < 1 ms high-frequency piezo "
        "dynamic seam roll radial/axial force and seam geometry observer, under-cover CO2 / N2 / "
        "steam-vac gassing barrier control, lifter cam in-feed spring force monitoring, and "
        "ISO 13849-1 Category 4 PL e dual safety interlocked transparent enclosure). "
        "Include bracketed SI physical units ([bar], [kN], [rpm], [cans/min], [um], [mm], [deg], "
        "[ms], [%], [deg C], [N], [Nm], [m3/h], [MPa]), 6x 2oo3 TMR sensor triads with "
        "discrepancy timers and bumpless degradation, 8x8 discrete state-space matrices (A, B, C, D) "
        "with Luenberger observer, unrolled receding-horizon MPC (N=8) with quadratic cost (Q, R, P) "
        "and slew limits, a 17-state PackML finite state machine, ANSI/ISA-18.2 multi-tier alarms "
        "with deadband hysteresis and 12-head reject logic, Cat 4 PL e safety interlocks, 32-bit "
        "bit-packed telemetry DWORDs, and rolling 50-can SPC Cpk capability buffers."
    )

    fenced_code = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": fenced_code}
        ]
    }

    out_dir = ROOT / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"SAVED_JSON={out_file}")

if __name__ == "__main__":
    main()
