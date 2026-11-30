# scratch/slab_caster_cooling/gen_assemble.py
"""
Orchestrates and concatenates all phases (0 to 7) of FB_Metallurgy_ContinuousCaster_SecondaryCooling_DynamicSolidification.
Performs pre-validation parity audits:
- FUNCTION_BLOCK and END_FUNCTION_BLOCK bounds
- Character count between 350,000 and 480,000
- Balanced IF/END_IF, CASE/END_CASE, FOR/END_FOR, WHILE/END_WHILE
- Balanced (* *) comment blocks
- Physical unit annotations presence
"""

import sys
import os
import re

# Ensure directory is on python path
dir_path = os.path.dirname(os.path.abspath(__file__))
if dir_path not in sys.path:
    sys.path.insert(0, dir_path)

from gen_p0_declarations import generate_phase0
from gen_p1_tmr_voting import generate_phase1
from gen_p2_statespace_observer import generate_phase2
from gen_p3_mpc_controller import generate_phase3
from gen_p4_packml_fsm import generate_phase4
from gen_p5_alarms import generate_phase5
from gen_p6_safety_sif import generate_phase6
from gen_p7_telemetry_spc import generate_phase7

def assemble_all() -> str:
    p0 = generate_phase0()
    p1 = generate_phase1()
    p2 = generate_phase2()
    p3 = generate_phase3()
    p4 = generate_phase4()
    p5 = generate_phase5()
    p6 = generate_phase6()
    p7 = generate_phase7()

    code = f"{p0}\n{p1}\n{p2}\n{p3}\n{p4}\n{p5}\n{p6}\n{p7}\n"
    return code

def verify_code(code: str):
    char_count = len(code)
    lines = code.splitlines()
    line_count = len(lines)
    print(f"Total Character Count: {char_count:,}")
    print(f"Total Line Count:      {line_count:,}")

    # Bounds check
    assert code.strip().startswith("FUNCTION_BLOCK FB_Metallurgy_ContinuousCaster_SecondaryCooling_DynamicSolidification"), "First line mismatch!"
    assert code.strip().endswith("END_FUNCTION_BLOCK"), "Last line mismatch!"

    # Comment parity
    open_c = code.count("(*")
    close_c = code.count("*)")
    print(f"Comments: (* = {open_c}, *) = {close_c}")
    assert open_c == close_c, f"Comment mismatch: (* {open_c} vs *) {close_c}"

    # Clean code for control parity
    no_comments = re.sub(r'\(\*[\s\S]*?\*\)', ' ', code)
    clean = re.sub(r'\'[^\']*\'', "''", no_comments)

    ifs = len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean, re.IGNORECASE))
    end_ifs = len(re.findall(r'\bEND_IF\b', clean, re.IGNORECASE))
    cases = len(re.findall(r'\b(?<!END_)CASE\b', clean, re.IGNORECASE))
    end_cases = len(re.findall(r'\bEND_CASE\b', clean, re.IGNORECASE))
    fors = len(re.findall(r'\b(?<!END_)FOR\b', clean, re.IGNORECASE))
    end_fors = len(re.findall(r'\bEND_FOR\b', clean, re.IGNORECASE))
    whiles = len(re.findall(r'\b(?<!END_)WHILE\b', clean, re.IGNORECASE))
    end_whiles = len(re.findall(r'\bEND_WHILE\b', clean, re.IGNORECASE))

    print(f"IF: {ifs} | END_IF: {end_ifs} (Diff: {ifs - end_ifs})")
    print(f"CASE: {cases} | END_CASE: {end_cases} (Diff: {cases - end_cases})")
    print(f"FOR: {fors} | END_FOR: {end_fors} (Diff: {fors - end_fors})")
    print(f"WHILE: {whiles} | END_WHILE: {end_whiles} (Diff: {whiles - end_whiles})")

    assert ifs == end_ifs, f"IF mismatch: {ifs} != {end_ifs}"
    assert cases == end_cases, f"CASE mismatch: {cases} != {end_cases}"
    assert fors == end_fors, f"FOR mismatch: {fors} != {end_fors}"
    assert whiles == end_whiles, f"WHILE mismatch: {whiles} != {end_whiles}"

    # Unit annotations check
    units = re.findall(r'\[[a-zA-Z0-9/%^°\-_ ]+\]', code)
    print(f"Physical Unit Annotations Count: {len(units)}")
    assert len(units) >= 5, "Not enough physical units!"

    # Character target check
    print(f"Target check: 350,000 <= {char_count:,} <= 480,000")
    if 350000 <= char_count <= 480000:
        print(">>> CHARACTER COUNT IS PERFECTLY IN SPECIFICATION RANGE! <<<")
    else:
        print(">>> CHARACTER COUNT OUT OF SPECIFICATION! ADJUST! <<<")

if __name__ == "__main__":
    code = assemble_all()
    verify_code(code)
