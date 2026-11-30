import json, glob, os

agents = [
    ('b31f10a1', 'Forging Press Fellow'),
    ('81baf9b7', 'Selective Jet Fellow'),
    ('0232aca5', 'Blown Film Fellow'),
    ('80daf2bd', 'Wheel Alignment Fellow'),
    ('e9742018', 'Continuous Caster Fellow'),
    ('d63de0ad', 'Electrolyte Filling Fellow'),
    ('961fc32d', 'Flip Chip Bonder Fellow'),
    ('9b124c3d', 'Mine Hoist Fellow')
]

print("=== ACTIVE SUBAGENT FLEET STATUS ===")
for aid, role in agents:
    matches = glob.glob(f'C:/Users/majip/.gemini/antigravity/brain/{aid}*/.system_generated/logs/transcript.jsonl')
    if not matches:
        print(f'{role} ({aid[:8]}): no transcript')
        continue
    with open(matches[0], 'r', encoding='utf-8') as f:
        lines = f.readlines()
    last = json.loads(lines[-1])
    idx = last.get('step_index')
    
    # find the last tool call or command
    recent_info = ''
    for l in reversed(lines):
        d = json.loads(l)
        if d.get('tool_calls'):
            c = d['tool_calls'][0]
            name = c.get('name')
            args = c.get('args', {})
            cmd = args.get('CommandLine') or args.get('Path') or str(args)[:50]
            recent_info = f'{name} -> {cmd[:65]}'
            break
        elif d.get('type') == 'GENERIC' and d.get('content'):
            c_text = d.get('content')
            if 'Command output:' in c_text:
                out = c_text.split('Command output:')[-1].strip().replace('\n', ' ')[:65]
                recent_info = f'Output: {out}'
                break
    print(f'{role} ({aid[:8]}): step {idx} | {recent_info}')

print("\n=== RECENT SWARM_RAW FILES ===")
for f in sorted(glob.glob('data/swarm_raw/agent_*.json'), key=os.path.getmtime, reverse=True)[:8]:
    sz = os.path.getsize(f)
    print(f'  {f}: {sz:,} bytes')
