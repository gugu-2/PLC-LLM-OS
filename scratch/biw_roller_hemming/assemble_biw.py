"""
assemble_biw.py
Assembles all modular parts for FB_Automotive_BIW_RoboticRollerHemming_LaserForceGuidance
and outputs the full .st file.
"""

from pathlib import Path
from part1_declarations import generate_part1
from part2_tmr_and_physics import generate_part2
from part3_mpc_unrolled import generate_part3
from part4_packml_and_hemming import generate_part4
from part5_alarms_sif_telemetry import generate_part5

def main():
    p1 = generate_part1()
    p2 = generate_part2()
    p3 = generate_part3()
    p4 = generate_part4()
    p5 = generate_part5()

    parts = [p1, p2, p3, p4, p5]
    for idx, p in enumerate(parts, 1):
        print(f"Part {idx}: {len(p):>9,} chars | {len(p.splitlines()):>6,} lines")

    full_st = "\n".join(parts) + "\n"
    out_path = Path(__file__).parent / "FB_Automotive_BIW_RoboticRollerHemming_LaserForceGuidance.st"
    out_path.write_text(full_st, encoding="utf-8")
    print(f"TOTAL  : {len(full_st):>9,} chars | {len(full_st.splitlines()):>6,} lines")
    print(f"Written: {out_path}")

if __name__ == "__main__":
    main()
