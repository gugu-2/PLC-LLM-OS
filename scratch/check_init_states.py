from pathlib import Path

text = Path('scratch/transmission/trans_p1b_init.py').read_text(encoding='utf-8')
idx = text.find('mA_Matrix')
print(text[idx-200:idx+1500])
