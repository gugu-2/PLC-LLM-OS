# scratch/brewery_lauter_tun_rake/gen_assemble.py
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import gen_p0_declarations
import gen_p1_tmr
import gen_p2_statespace
import gen_p3_mpc
import gen_p4_fsm
import gen_p5_alarms
import gen_p6_safety
import gen_p7_telemetry

def build_full_st(num_pgd_iters=1):
    parts = [
        ("gen_p0_declarations", gen_p0_declarations.generate_declarations()),
        ("gen_p1_tmr", gen_p1_tmr.generate_tmr()),
        ("gen_p2_statespace", gen_p2_statespace.generate_statespace()),
        ("gen_p3_mpc", gen_p3_mpc.generate_mpc(num_pgd_iters=num_pgd_iters)),
        ("gen_p4_fsm", gen_p4_fsm.generate_fsm()),
        ("gen_p5_alarms", gen_p5_alarms.generate_alarms()),
        ("gen_p6_safety", gen_p6_safety.generate_safety()),
        ("gen_p7_telemetry", gen_p7_telemetry.generate_telemetry()),
    ]
    for name, txt in parts:
        print(f"  {name:22s}: {len(txt):>8,} chars | {len(txt.splitlines()):>5,} lines")
    full_code = "\n".join(txt for _, txt in parts)
    print(f"  TOTAL                 : {len(full_code):>8,} chars | {len(full_code.splitlines()):>5,} lines")
    return full_code

if __name__ == "__main__":
    iters = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    code = build_full_st(num_pgd_iters=iters)
    out_path = Path(__file__).resolve().parent / "FB_FoodBev_Brewery_LauterTun_DynamicDifferentialRake.st"
    out_path.write_text(code, encoding="utf-8")
    print(f"Wrote ST file to {out_path}")
