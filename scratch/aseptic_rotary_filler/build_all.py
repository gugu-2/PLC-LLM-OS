"""
Assembler for FB_FoodBev_Aseptic_RotaryFiller_LN2Sparging_Monoblock
Combines all 8 modular phases, reports per-phase character counts, writes .st file.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

from p1_declarations import generate_declarations
from p2_tmr_voting import generate_tmr_voting
from p3_state_space_observer import generate_state_space_observer
from p4_mpc_controller import generate_mpc_controller
from p5_packml_fsm import generate_packml_fsm
from p6_isa18_alarms import generate_isa18_alarms
from p7_safety_sif import generate_safety_sif
from p8_telemetry_spc import generate_telemetry_spc

def assemble():
    parts = [
        ("p1_declarations", generate_declarations()),
        ("p2_tmr_voting", generate_tmr_voting()),
        ("p3_state_space_observer", generate_state_space_observer()),
        ("p4_mpc_controller", generate_mpc_controller()),
        ("p5_packml_fsm", generate_packml_fsm()),
        ("p6_isa18_alarms", generate_isa18_alarms()),
        ("p7_safety_sif", generate_safety_sif()),
        ("p8_telemetry_spc", generate_telemetry_spc()),
    ]
    total_text = "\n".join(p[1] for p in parts)
    for name, txt in parts:
        print(f"  {name:26s}: {len(txt):9,d} chars")
    print(f"  {'TOTAL':26s}: {len(total_text):9,d} chars")

    out_st = Path(__file__).parent / "FB_FoodBev_Aseptic_RotaryFiller_LN2Sparging_Monoblock.st"
    out_st.write_text(total_text, encoding="utf-8")
    print(f"Wrote {out_st}")

if __name__ == "__main__":
    assemble()
