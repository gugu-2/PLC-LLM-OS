"""assemble.py — Assemble modular ST builders into FB_Automotive_EV_Battery_CTP_GapFillerDispense_Profilometry.st"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

from p1_vars import generate_p1_vars
from p2_tmr import generate_p2_tmr
from p7_safety import generate_p7_safety
from p5_packml import generate_p5_packml
from p3_observer import generate_p3_observer
from p4_mpc import generate_p4_mpc
from p6_alarms import generate_p6_alarms
from p8_telemetry import generate_p8_telemetry

def main():
    parts = [
        generate_p1_vars(),
        generate_p2_tmr(),
        generate_p7_safety(),
        generate_p5_packml(),
        generate_p3_observer(),
        generate_p4_mpc(),
        generate_p6_alarms(),
        generate_p8_telemetry(),
    ]
    full_code = "\n".join(parts)
    out_path = Path(__file__).parent / "FB_Automotive_EV_Battery_CTP_GapFillerDispense_Profilometry.st"
    out_path.write_text(full_code, encoding="utf-8")
    print(f"Assembled {out_path} ({len(full_code):,} chars, {len(full_code.splitlines()):,} lines)")

if __name__ == "__main__":
    main()
