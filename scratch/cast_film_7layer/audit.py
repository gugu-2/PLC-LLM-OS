import re
import json
from pathlib import Path

d = json.loads(Path("data/swarm_raw/agent_23217534.json").read_text(encoding="utf-8"))
msg = d["messages"][1]["content"]
bt = chr(96) * 3
assert msg.startswith(f"{bt}iec-st\nFUNCTION_BLOCK FB_Plastics_CastFilm_7Layer_AutomaticDieBolt\n"), "Bad start"
assert msg.endswith(f"\nEND_FUNCTION_BLOCK\n{bt}"), "Bad end"
code = msg[len(f"{bt}iec-st\n"):-len(f"\n{bt}")]
print("JSON assistant len:", len(msg), "Code len:", len(code))

var_blocks = re.findall(r"\b(?:VAR_INPUT|VAR_OUTPUT|VAR)\b([\s\S]*?)\bEND_VAR\b", code)
declared = set()
for vb in var_blocks:
    vb_nc = re.sub(r"\(\*[\s\S]*?\*\)", " ", vb)
    for m in re.finditer(r"^\s*([a-zA-Z_]\w*)\s*:", vb_nc, re.M):
        declared.add(m.group(1))
print("Declared vars:", len(declared))

last_ev = code.rfind("END_VAR")
body = code[last_ev+7:]
body_nc = re.sub(r"\(\*[\s\S]*?\*\)", " ", body)
keywords = {
    "IF","THEN","ELSIF","ELSE","END_IF","CASE","OF","END_CASE","FOR","TO","DO","END_FOR",
    "WHILE","END_WHILE","AND","OR","NOT","XOR","MOD","TRUE","FALSE",
    "INT_TO_REAL","INT_TO_DWORD","SQRT","ABS","EXP","SHL","DWORD","END_FUNCTION_BLOCK"
}
tokens = set(re.findall(r"\b[a-zA-Z_][a-zA-Z0-9_]*\b", body_nc))
undeclared = [t for t in tokens if t not in declared and t not in keywords and not re.match(r"^[0-9A-Fa-f]+$", t)]
print("Potentially undeclared:", sorted(undeclared))

# Also check for ellipsis or TODO placeholders
stubs = re.findall(r"(?:\.\.\.|TODO|rest of code|placeholder)", code, re.I)
print("Stub/placeholder hits:", len(stubs))
