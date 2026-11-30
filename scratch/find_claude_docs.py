import os

print('Searching for "claude" across .md files in the project:')
matches = []
for root, dirs, files in os.walk('.'):
    if any(x in root for x in ['.git', '.venv', 'cloned_repos']):
        continue
    for f in files:
        if f.endswith('.md'):
            p = os.path.join(root, f)
            try:
                with open(p, 'r', encoding='utf-8', errors='ignore') as fp:
                    content = fp.read()
                    if 'claude' in content.lower():
                        matches.append(p)
            except Exception as e:
                pass

for m in matches:
    print(f'  FOUND: {m}')
