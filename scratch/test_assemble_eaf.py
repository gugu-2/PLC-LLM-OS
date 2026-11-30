# scratch/test_assemble_eaf.py
import scratch.eaf_part1_header_io as p1
import scratch.eaf_part2_tmr_and_observer as p2
import scratch.eaf_part3_mpc_fsm_alarms as p3

l1 = p1.get_part1_lines()
l2 = p2.get_part2_lines()
l3 = p3.get_part3_lines()

all_lines = l1 + l2 + l3
full_code = "\n".join(all_lines)

print(f"Total lines: {len(all_lines):,}")
print(f"Total characters: {len(full_code):,}")

# Test with validate_iec
from validate_iec import check_parity
res = check_parity(full_code, min_chars=100_000)
print("Verdict:", res["verdict"])
print("Errors:", res["errors"])
print("Warnings:", res["warnings"])
print("Counts:", res["counts"])
