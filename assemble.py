# assemble.py
import os
import sys
import uuid
import json

from header import get_header
from declarations import get_declarations
from phase1_tmr import get_phase1
from phase2_statespace import get_phase2
from phase3_mpc import get_phase3
from phase4_hotrunner import get_phase4
from phase5_fsm import get_phase5
from phase6_alarms import get_phase6

header = get_header()
decl = get_declarations()
p1 = get_phase1()
p2 = get_phase2()
p3 = get_phase3()
p4 = get_phase4()
p5 = get_phase5()
p6 = get_phase6()

code_parts = [header, decl, p1, p2, p3, p4, p5, p6]
full_code = "\n".join(code_parts)

print("Total raw code length:", len(full_code))

from validate_iec import check_parity
parity_res = check_parity(full_code, min_chars=50000)
print("Check Parity Verdict:", parity_res["verdict"])
print("Errors:", parity_res["errors"])
print("Warnings:", parity_res["warnings"])
print("Counts:", parity_res["counts"])
