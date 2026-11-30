"""Assemble all modular ST parts, measure character counts per part, and write output .st file."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import part0_declarations
import part1_tmr_voting
import part2_statespace_observer
import part3_mpc_controller
import part4_packml_fsm
import part5_isa18_alarms
import part6_safety_telemetry

def main():
    parts = [
        ("Part 0 (Declarations)", part0_declarations.generate_part0()),
        ("Part 1 (Init + TMR)",   part1_tmr_voting.generate_part1()),
        ("Part 2 (SS Observer)",  part2_statespace_observer.generate_part2()),
        ("Part 3 (MPC N=8)",      part3_mpc_controller.generate_part3()),
        ("Part 4 (PackML FSM)",   part4_packml_fsm.generate_part4()),
        ("Part 5 (ISA-18.2)",     part5_isa18_alarms.generate_part5()),
        ("Part 6 (Safety + SPC)", part6_safety_telemetry.generate_part6()),
    ]
    total = 0
    for name, txt in parts:
        print(f"{name:24s}: {len(txt):8,d} chars | {len(txt.splitlines()):6,d} lines")
        total += len(txt)
    full_code = "\n".join(txt for _, txt in parts)
    print(f"{'TOTAL ASSEMBLED':24s}: {len(full_code):8,d} chars | {len(full_code.splitlines()):6,d} lines")

    out_st = Path(__file__).parent / "FB_Steel_ElectricArcFurnace_ElectrodeImpedanceRegulator.st"
    out_st.write_text(full_code, encoding="utf-8")
    print(f"Wrote {out_st}")

if __name__ == "__main__":
    main()
