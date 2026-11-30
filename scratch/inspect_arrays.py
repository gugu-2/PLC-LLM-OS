import re
from pathlib import Path

text = Path('scratch/transmission/trans_p1_vars.py').read_text(encoding='utf-8')
arrays = re.findall(r'lines\.append\(\"\s*([a-zA-Z0-9_]+)\s*:\s*(ARRAY\[[^\]]+\]\s*OF\s*[^;]+;)', text)
print(f"Total arrays/matrices declared: {len(arrays)}")
for name, typ in arrays:
    print(f"  {name} : {typ}")
