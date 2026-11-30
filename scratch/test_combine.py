import sys
sys.path.insert(0, ".")
sys.path.insert(0, "scratch")

from generate_st import PART_1_HEADER_IO
from generate_st_part2 import PART_2_VAR
from generate_st_part3 import PART_3_PHASE1
from generate_st_part4 import PART_4_PHASE2
from generate_st_part5 import PART_5_PHASE3
from generate_st_part6 import PART_6_PHASE4
from generate_st_part7 import PART_7_PHASE5
from validate_iec import check_parity

full_code = PART_1_HEADER_IO + "\n" + PART_2_VAR + "\n" + PART_3_PHASE1 + "\n" + PART_4_PHASE2 + "\n" + PART_5_PHASE3 + "\n" + PART_6_PHASE4 + "\n" + PART_7_PHASE5

print(f"Total character count: {len(full_code):,}")
print(f"Total line count: {len(full_code.splitlines()):,}")

res = check_parity(full_code, min_chars=50000)
print("Verdict:", res["verdict"])
print("Counts:", res["counts"])
if res["errors"]:
    print("Errors:")
    for e in res["errors"]:
        print("  -", e)
if res["warnings"]:
    print("Warnings:")
    for w in res["warnings"]:
        print("  -", w)
