# scratch/test_chassis_parity.py
import sys
from pathlib import Path
from build_chassis_nutrunner import generate_code
sys.path.append(str(Path(".").resolve()))
from validate_iec import check_parity

code = generate_code()
res = check_parity(code, min_chars=50000)
print("Verdict:", res["verdict"])
print("Char count:", res["counts"]["char_count"])
print("Counts:", res["counts"])
if res["errors"]:
    print("Errors:")
    for e in res["errors"]:
        print("  -", e)
if res["warnings"]:
    print("Warnings:")
    for w in res["warnings"]:
        print("  -", w)
