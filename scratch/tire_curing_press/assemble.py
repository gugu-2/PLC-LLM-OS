"""
Assemble all parts of FB_Plastics_TireCuring_HydraulicDomePress_Bladder
and report exact character counts per phase.
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import part1_header_io
import part2_phase1_tmr
import part3_phase2_observer
import part4_phase3_mpc
import part5_phase4_fsm
import part6_phase5_alarms
import part7_phase6_sif
import part8_phase7_telemetry


def build_st_code() -> str:
    p1 = part1_header_io.generate_part1()
    extra_vars = "\n\n".join([
        part2_phase1_tmr.generate_part2_vars(),
        part3_phase2_observer.generate_part3_vars(),
        part4_phase3_mpc.generate_part4_vars(),
        part5_phase4_fsm.generate_part5_vars(),
        part7_phase6_sif.generate_part7_vars(),
        part8_phase7_telemetry.generate_part8_vars(),
    ])
    # Insert extra_vars right before the closing END_VAR of the VAR block (3rd END_VAR)
    parts_split = p1.split("END_VAR")
    assert len(parts_split) == 4, f"Expected 3 END_VAR blocks, got {len(parts_split) - 1}"
    p1_full = (
        parts_split[0] + "END_VAR"
        + parts_split[1] + "END_VAR"
        + parts_split[2] + "\n" + extra_vars + "\nEND_VAR"
        + parts_split[3]
    )

    p2 = part2_phase1_tmr.generate_part2_body()
    p3 = part3_phase2_observer.generate_part3_body()
    p4 = part4_phase3_mpc.generate_part4_body()
    p5 = part5_phase4_fsm.generate_part5_body()
    p6 = part6_phase5_alarms.generate_part6_body()
    p7 = part7_phase6_sif.generate_part7_body()
    p8 = part8_phase7_telemetry.generate_part8_body()

    sections = [
        ("Part1_Header_IO_Init", p1_full),
        ("Part2_Phase1_TMR", p2),
        ("Part3_Phase2_Observer_Cure", p3),
        ("Part4_Phase3_MPC_PGD", p4),
        ("Part5_Phase4_PackML_FSM", p5),
        ("Part6_Phase5_Alarms", p6),
        ("Part7_Phase6_Safety_SIF", p7),
        ("Part8_Phase7_Telemetry_SPC", p8),
    ]
    for name, sec in sections:
        print(f"{name:30s}: {len(sec):8,d} chars")

    full_code = "\n".join(sec for _, sec in sections)
    print(f"{'TOTAL':30s}: {len(full_code):8,d} chars")
    return full_code


if __name__ == "__main__":
    out_path = Path(__file__).parent / "FB_Plastics_TireCuring_HydraulicDomePress_Bladder.st"
    code = build_st_code()
    out_path.write_text(code, encoding="utf-8")
    print(f"Wrote {out_path}")
