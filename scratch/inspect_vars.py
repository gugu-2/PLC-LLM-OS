import sys
from pathlib import Path

content = Path('scratch/transmission/trans_p1_vars.py').read_text(encoding='utf-8')
idx = content.find('lines.append("VAR")')
print("Index:", idx)
if idx != -1:
    print(content[idx:idx+3000])
else:
    # Look for VAR in output
    import importlib.util
    spec = importlib.util.spec_from_file_location("trans_p1", "scratch/transmission/trans_p1_vars.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    st = mod.generate_header_and_vars()
    v_idx = st.find("\nVAR\n")
    print("In generated ST, VAR index:", v_idx)
    print(st[v_idx:v_idx+2000])
