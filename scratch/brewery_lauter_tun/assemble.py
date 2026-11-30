# scratch/brewery_lauter_tun/assemble.py
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import p1_vars
import p2_tmr
import p3_observer
import p4_mpc
import p5_fsm
import p6_alarms
import p7_safety
import p8_telemetry

def build_full_st(num_pgd_iters=3):
    parts = [
        ("p1_vars", p1_vars.generate_vars()),
        ("p2_tmr", p2_tmr.generate_tmr()),
        ("p3_observer", p3_observer.generate_observer()),
        ("p4_mpc", p4_mpc.generate_mpc(num_pgd_iters=num_pgd_iters)),
        ("p5_fsm", p5_fsm.generate_fsm()),
        ("p6_alarms", p6_alarms.generate_alarms()),
        ("p7_safety", p7_safety.generate_safety()),
        ("p8_telemetry", p8_telemetry.generate_telemetry()),
    ]
    for name, txt in parts:
        print(f"  {name:15s}: {len(txt):>8,} chars | {len(txt.splitlines()):>5,} lines")
    full_code = "\n".join(txt for _, txt in parts)
    print(f"  TOTAL          : {len(full_code):>8,} chars | {len(full_code.splitlines()):>5,} lines")
    return full_code

if __name__ == "__main__":
    iters = int(sys.argv[1]) if len(sys.argv) > 1 else 3
    code = build_full_st(num_pgd_iters=iters)
    out_path = Path(__file__).resolve().parent / "FB_FoodBev_Brewery_LauterTun_DifferentialPressureDifferentialRake.st"
    out_path.write_text(code, encoding="utf-8")
    print(f"Wrote {out_path}")
