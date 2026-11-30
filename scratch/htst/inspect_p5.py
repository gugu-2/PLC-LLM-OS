import sys
sys.path.append('scratch/htst')
import htst_p5_packml
import re

text = htst_p5_packml.generate_p5_packml()
print("Total length:", len(text))

# Find case blocks
cases = re.findall(r'CASE\s+(\w+)\s+OF([\s\S]*?)END_CASE;', text)
print("Found cases:", len(cases))
for var, body in cases:
    labels = re.findall(r'^\s*([0-9]+)\s*:\s*\(\*([^*]+)\*\)', body, re.M)
    print(f"CASE {var}: {len(labels)} labels")
    for num, comment in labels:
        print(f"  State {num}: {comment.strip()}")
