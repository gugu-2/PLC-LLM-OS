#!/usr/bin/env python3
"""
check_assembly_stats.py
Checks characters and lines for all part files.
"""

import os

part_files = [
    "scratch/hot_strip_mill_7stand/part0_header_io.st",
    "scratch/hot_strip_mill_7stand/part1_var.st",
    "scratch/hot_strip_mill_7stand/part2_safety_cat4.st",
    "scratch/hot_strip_mill_7stand/part3_tmr_2oo3.st",
    "scratch/hot_strip_mill_7stand/part4_bisra_hagc.st",
    "scratch/hot_strip_mill_7stand/part5_looper_thermal_crown.st",
    "scratch/hot_strip_mill_7stand/part6_state_space.st",
    "scratch/hot_strip_mill_7stand/part7_mpc_optimizer.st",
    "scratch/hot_strip_mill_7stand/part8_packml_fsm.st",
    "scratch/hot_strip_mill_7stand/part9_isa182_alarms.st",
    "scratch/hot_strip_mill_7stand/part10_telemetry_spc.st",
]

total_chars = 0
total_lines = 0

print("Checking part files:")
for pf in part_files:
    if os.path.exists(pf):
        with open(pf, "r", encoding="utf-8") as f:
            c = f.read()
            l = len(c.splitlines())
            total_chars += len(c)
            total_lines += l
            print(f"  {pf:<60} : {len(c):>8,} chars | {l:>6,} lines")
    else:
        print(f"  MISSING: {pf}")

print("="*80)
print(f"TOTAL ASSEMBLED CHARS: {total_chars:,}")
print(f"TOTAL ASSEMBLED LINES: {total_lines:,}")
print("TARGET WINDOW: 350,000 to 480,000 chars")
if 350000 <= total_chars <= 480000:
    print("STATUS: >>> PERFECT FIT IN TARGET WINDOW! <<<")
elif total_chars < 350000:
    print(f"STATUS: UNDERFLOW by {350000 - total_chars:,} chars")
else:
    print(f"STATUS: OVERFLOW by {total_chars - 480000:,} chars")
print("="*80)
