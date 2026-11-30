from pathlib import Path
import re

text = Path('scratch/transmission/trans_p1_vars.py').read_text(encoding='utf-8')
comments = re.findall(r'lines\.append\(\"\s*(\(\*\s*[-=]*\s*SECTION[^*]+\*\))\s*\"\)', text, re.IGNORECASE)
if not comments:
    comments = re.findall(r'lines\.append\(\"\s*(\(\*[^)]+\*)\s*\"\)', text)
for c in comments:
    print(c)
