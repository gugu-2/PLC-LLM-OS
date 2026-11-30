# scratch/build_complete_station.py
# Complete assembler for FB_Automotive_BIW_RollerHemmingFramingStation
import os
import sys

def build_all():
    from build_biw_framing import get_var_block
    var_text = get_var_block()

    # Now let's build Phase 1 to Phase 7
    # Let's write them into modular python generator files
    print(f"VAR block length: {len(var_text)} chars")

if __name__ == "__main__":
    build_all()
