"""
Assembles all modular IEC 61131-3 ST sections into a single Function Block,
validates syntax & character count, and saves the dataset JSON to data/swarm_raw/.
"""
import sys
import json
import uuid
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from p0_config import FB_NAME, USER_PROMPT
from p1_vars import build_vars
from p2_tmr import build_tmr
from p3_observer import build_observer
from p4_mpc import build_mpc
from p5_packml import build_packml
from p6_alarms import build_alarms
from p7_safety import build_safety
from p8_telemetry import build_telemetry
from validate_iec import check_parity


def main():
    sections = [
        ("p1_vars", build_vars()),
        ("p2_tmr", build_tmr()),
        ("p3_observer", build_observer()),
        ("p4_mpc", build_mpc()),
        ("p5_packml", build_packml()),
        ("p6_alarms", build_alarms()),
        ("p7_safety", build_safety()),
        ("p8_telemetry", build_telemetry()),
    ]

    for name, text in sections:
        print(f"  {name:<15} : {len(text):>9,} chars")

    full_st = "".join(t for _, t in sections)
    print(f"\nTOTAL ST CHARS    : {len(full_st):,} chars")

    st_path = Path(__file__).resolve().parent / f"{FB_NAME}.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Wrote ST file     : {st_path}")

    res = check_parity(full_st, min_chars=350_000, max_chars=480_000)
    print("PARITY CHECK      :", json.dumps(res, indent=2))

    if res["verdict"] != "PASS" or res["warnings"]:
        print("WARNING OR FAIL DETECTED — inspect counts/char_count before packaging.")
        sys.exit(1)

    fenced_code = f"```iec-st\n{full_st.rstrip()}\n```"
    record = {
        "domain": "automotive_commercial_vehicles",
        "subdomain": "ev_battery_laser_welding_dispensing",
        "system": FB_NAME,
        "char_count": len(full_st),
        "verification": res,
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": fenced_code},
        ],
    }

    out_dir = ROOT / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)
    print(f"PACKAGED JSON     : {out_file}")


if __name__ == "__main__":
    main()
