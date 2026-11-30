# scratch/check_size.py
import sys
import os

from build_plastics_cast_film import get_header, get_var_input, get_var_output, get_var_internal
from gen_phases_0_to_3 import get_phase0, get_phase1, get_phase2, get_phase3
from gen_phases_4_to_6 import get_phase4, get_phase5, get_phase6
from gen_phases_7_to_9 import get_phase7, get_phase8, get_phase9

sections = [
    get_header(),
    get_var_input(),
    get_var_output(),
    get_var_internal(),
    get_phase0(),
    get_phase1(),
    get_phase2(),
    get_phase3(),
    get_phase4(),
    get_phase5(),
    get_phase6(),
    get_phase7(),
    get_phase8(),
    get_phase9()
]

full_code = "\n".join(sections)
print(f"Total characters: {len(full_code):,}")
print(f"Total lines: {len(full_code.splitlines()):,}")

# Check parity
import re
stripped_text = full_code.strip()
no_comments = re.sub(r'\(\*[\s\S]*?\*\)', ' ', stripped_text)
clean_code = re.sub(r'\'[^\']*\'', "''", no_comments)

ifs = len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean_code, re.IGNORECASE))
end_ifs = len(re.findall(r'\bEND_IF\b', clean_code, re.IGNORECASE))
cases = len(re.findall(r'\b(?<!END_)CASE\b', clean_code, re.IGNORECASE))
end_cases = len(re.findall(r'\bEND_CASE\b', clean_code, re.IGNORECASE))
fors = len(re.findall(r'\b(?<!END_)FOR\b', clean_code, re.IGNORECASE))
end_fors = len(re.findall(r'\bEND_FOR\b', clean_code, re.IGNORECASE))
whiles = len(re.findall(r'\b(?<!END_)WHILE\b', clean_code, re.IGNORECASE))
end_whiles = len(re.findall(r'\bEND_WHILE\b', clean_code, re.IGNORECASE))
fb_starts = len(re.findall(r'\b(?<!END_)FUNCTION_BLOCK\b', clean_code, re.IGNORECASE))
fb_ends = len(re.findall(r'\bEND_FUNCTION_BLOCK\b', clean_code, re.IGNORECASE))
open_comments = full_code.count("(*")
close_comments = full_code.count("*)")

print("PARITY AUDIT:")
print(f"  IF: {ifs} | END_IF: {end_ifs} -> Diff: {ifs - end_ifs}")
print(f"  CASE: {cases} | END_CASE: {end_cases} -> Diff: {cases - end_cases}")
print(f"  FOR: {fors} | END_FOR: {end_fors} -> Diff: {fors - end_fors}")
print(f"  WHILE: {whiles} | END_WHILE: {end_whiles} -> Diff: {whiles - end_whiles}")
print(f"  FB: {fb_starts} | END_FB: {fb_ends} -> Diff: {fb_starts - fb_ends}")
print(f"  Comments: (*={open_comments} | *)={close_comments} -> Diff: {open_comments - close_comments}")
