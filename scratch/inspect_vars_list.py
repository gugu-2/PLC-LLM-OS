import re
from pathlib import Path

lines = Path('scratch/transmission/trans_p1_vars.py').read_text(encoding='utf-8').splitlines()
vars_found = []
for l in lines:
    m = re.search(r'lines\.append\(\"\s*([a-zA-Z0-9_]+)\s*:', l)
    if m:
        vars_found.append(m.group(1))

print(f"Total variables declared: {len(vars_found)}")
print("First 30 variables:")
for v in vars_found[:30]:
    print(" ", v)
print("Last 30 variables:")
for v in vars_found[-30:]:
    print(" ", v)
