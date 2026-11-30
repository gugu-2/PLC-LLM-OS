from pathlib import Path

text = Path('scratch/transmission/trans_p1_vars.py').read_text(encoding='utf-8')
idx = text.find('aX_StateEstimate')
print(text[idx-200:idx+1200])
