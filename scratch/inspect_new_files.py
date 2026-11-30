import json
import os
import sys
import glob

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from validate_iec import validate_iec_st, validate_json_file

files = [
    'data/swarm_raw/agent_bca6235a.json',
    'data/swarm_raw/agent_e614d1f6.json',
    'data/swarm_raw/agent_f1fa124b.json',
    'data/swarm_raw/agent_f2ac6f43.json'
]

for f in files:
    if os.path.exists(f):
        data = json.load(open(f, encoding='utf-8'))
        task = data.get('system_name', data.get('task_name', data.get('title', 'Unknown')))
        sector = data.get('sector', data.get('domain', 'Unknown'))
        print(f"File: {f}")
        print(f"  Filesize: {os.path.getsize(f)} bytes")
        print(f"  Task: {task} | Sector: {sector}")
        
        ok, errors, warnings, stats = validate_json_file(f, min_chars=200000)
        print(f"  Validation: ok={ok}, errors={len(errors)}, warnings={len(warnings)}")
        if stats:
            print(f"  Stats: chars={stats.get('char_count')}, lines={stats.get('line_count')}, IFs={stats.get('if_count')}")
        if not ok:
            for err in errors[:5]:
                print(f"    ERROR: {err}")
        print("-" * 50)
