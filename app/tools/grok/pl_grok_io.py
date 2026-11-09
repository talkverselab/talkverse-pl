"""폴란드어 회화 JSON ↔ Grok 재작성용 txt.
  python3 tools/grok/pl_grok_io.py export <id>...   → data/review/grok/src/<id>.txt
  python3 tools/grok/pl_grok_io.py check <id>       → out/<id>.md 를 읽어 줄 수·화자·형식 검사(파일은 안 바꿈)
"""
import json, glob, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DLG = os.path.join(ROOT, 'assets/data/dialogues')
SRC = os.path.join(ROOT, 'data/review/grok/src'); OUT = os.path.join(ROOT, 'data/review/grok/out')
RULES = os.path.join(ROOT, 'docs/DIALOGUE_RULES_pl.md')

def path(i):
    p = glob.glob(f'{DLG}/R*/*/{i}.json')
    if not p: sys.exit(f'없음: {i}')
    return p[0]

def fixes():
    m = {}
    for l in open(RULES, encoding='utf8'):
        c = [x.strip() for x in l.split('|')]
        if len(c) >= 5 and re.match(r'r\d_', c[1]): m[c[1]] = c[3]
    return m

def export(i):
    d = json.load(open(path(i), encoding='utf8')); fx = fixes()
    L = [f'=== {i}', f"kind: {d['kind']}", f"title: {d['title']}", f"emoji: {d['emoji']}", f"scene: {d['scene']}",
         f"b: {d['speakers'].get('B')}", f"register: {d['register']}", f"twist: {d['twist_type']}",
         f"goal: {d['goal']}", f"expressions: {'; '.join(d['expressions'])}",
         'inflect: ' + ' / '.join(' → '.join(x) for x in d['inflect'])]
    if i in fx: L.append(f'fix: {fx[i]}')
    for t in d['turns']:
        row = [str(t['num']), t['speaker'], t['es'], t.get('es_f') or '-', t['ko'] or '', t.get('note') or '', 'emotion=' + (t.get('emotion') or 'neutral')]
        if t.get('twist'): row.append('TWIST')
        L.append(' | '.join(row))
    os.makedirs(SRC, exist_ok=True)
    open(f'{SRC}/{i}.txt', 'w', encoding='utf8').write('\n'.join(L) + '\n')

def parse(i):
    s = open(f'{OUT}/{i}.md', encoding='utf8').read()
    m = re.search(r'```[a-z]*\n(.*?)```', s, re.S); s = m.group(1) if m else s
    return [[c.strip() for c in l.split('|')] for l in s.splitlines() if re.match(r'\s*\d+\s*\|', l)]

def check(i):
    d = json.load(open(path(i), encoding='utf8')); rows = parse(i); err = []
    if len(rows) != len(d['turns']): err.append(f'줄 수 {len(rows)} ≠ {len(d["turns"])}')
    for t, r in zip(d['turns'], rows):
        if len(r) < 7: err.append(f'{t["num"]}: 칸 {len(r)}'); continue
        if r[1] != t['speaker']: err.append(f'{t["num"]}: 화자 {r[1]}≠{t["speaker"]}')
        if r[2] == t['es']: err.append(f'{t["num"]}: 그대로')
        if t.get('es_f') and r[3] in ('-',''): err.append(f'{t["num"]}: es_f 빠짐')
        if not r[6].startswith('emotion='): err.append(f'{t["num"]}: emotion 없음')
    print(i, 'OK' if not err else '; '.join(err)); return not err

if __name__ == '__main__':
    cmd, ids = sys.argv[1], sys.argv[2:]
    for i in ids: export(i) if cmd == 'export' else check(i)
