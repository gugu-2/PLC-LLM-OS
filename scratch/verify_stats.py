# scratch/verify_stats.py
import json
import re

with open('data/swarm_raw/agent_1a19e8f4.json', 'r', encoding='utf-8') as f:
    d = json.load(f)

content = d['messages'][1]['content']
st_blocks = re.findall(r'```(?:iec-st)?\s*([\s\S]*?)```', content)
st = st_blocks[0].strip()

lines = [l.strip() for l in st.splitlines() if l.strip()]
print('First line:', lines[0])
print('Last line:', lines[-1])
print('Structured Text Char Count:', len(st))
print('Total Non-Empty Lines:', len(lines))

no_c = re.sub(r'\(\*[\s\S]*?\*\)', ' ', st)
clean_code = re.sub(r'\'[^\']*\'', "''", no_c)

ifs = len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean_code, re.I))
end_ifs = len(re.findall(r'\bEND_IF\b', clean_code, re.I))
cases = len(re.findall(r'\b(?<!END_)CASE\b', clean_code, re.I))
end_cases = len(re.findall(r'\bEND_CASE\b', clean_code, re.I))
fors = len(re.findall(r'\b(?<!END_)FOR\b', clean_code, re.I))
end_fors = len(re.findall(r'\bEND_FOR\b', clean_code, re.I))

open_comments = st.count('(*')
close_comments = st.count('*)')
units = re.findall(r'\[[a-zA-Z0-9/%^°\-_ ]+\]', st)

print(f"IF: {ifs} | END_IF: {end_ifs}")
print(f"CASE: {cases} | END_CASE: {end_cases}")
print(f"FOR: {fors} | END_FOR: {end_fors}")
print(f"Comments (*): {open_comments} | Comments (*): {close_comments}")
print(f"Physical units in comments: {len(units)}")
print("Verification complete.")
