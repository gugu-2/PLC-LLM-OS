import re

with open('scratch/test_spotweld.st', 'r', encoding='utf-8') as f:
    text = f.read()

idx = text.find('(* ==================================================================================================== *)\n(* PHASE 1B')
var_section = text[:idx]

declared = set(re.findall(r'^\s*([a-zA-Z0-9_]+)\s*:', var_section, re.M))
print('Total declared vars in ST:', len(declared))
print('Safety vars:', [v for v in sorted(list(declared)) if any(w in v for w in ['Safe', 'Stop', 'Gate', 'Zone', 'Interlock'])])
print('Dresser vars:', [v for v in sorted(list(declared)) if any(w in v for w in ['Dress', 'Cap', 'Tip', 'Wear'])])
print('Alarm vars:', [v for v in sorted(list(declared)) if 'Alarm' in v])
