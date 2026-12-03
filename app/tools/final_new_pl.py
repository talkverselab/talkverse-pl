#!/usr/bin/env python3
"""밑글 + 젬마 변형 + 고른 줄(data/review/new/picks.tsv) → 확정본 data/review/new/final/<편>.md (젬마 답이 있는 편만).
줄 형식은 밑글과 같고 끝에 출처 칸(젬마 / 젬마+Claude / 밑글)이 붙는다. picks 에 없는 줄은 밑글."""
import glob, json, os, re, collections
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N = f'{R}/data/review/new'
SRC = {'G': '젬마', 'GC': '젬마+Claude', 'D': '밑글'}
picks = {}
for l in open(f'{N}/picks.tsv', encoding='utf-8'):
    if l.startswith('#') or not l.strip(): continue
    e, n, s, pl, f, ko = l.rstrip('\n').split('\t')
    picks[(e, n)] = (s, pl, f, ko)
os.makedirs(f'{N}/final', exist_ok=True)
cnt = collections.Counter(); eps = 0; cur = None; buf = []
def flush():
    global eps
    if cur and os.path.exists(f'{N}/gemma/{cur}.json'):
        open(f'{N}/final/{cur}.md', 'w', encoding='utf-8').write(''.join(buf)); eps += 1
for p in sorted(glob.glob(f'{N}/draft/*.md')):
    for l in open(p, encoding='utf-8'):
        if l.startswith('==='):
            flush(); cur = l.lstrip('= ').split('|')[0].strip(); buf = [l]; continue
        m = re.match(r'(\d+) \|', l)
        if m:
            c = [x.strip() for x in l.rstrip('\n').split('|')]
            s, pl, f, ko = picks.get((cur, m.group(1)), ('D', c[2], c[3], '-'))
            if s != 'D':
                g = json.load(open(f'{N}/gemma/{cur}.json', encoding='utf-8')).get(m.group(1), []) if os.path.exists(f'{N}/gemma/{cur}.json') else []
                assert s == "GC" or pl in [x.strip() for x in g], (cur, m.group(1), pl, g)
            c[2], c[3] = pl, f
            if ko != '-': c[4] = ko
            key = c[5].split('=')[0].strip()
            if c[5] != '-' and '...' not in key and '/' not in key and key.lower().rstrip('?!.') not in pl.lower(): print('핵심 표현 사라짐', cur, m.group(1), key, '|', pl)
            if os.path.exists(f'{N}/gemma/{cur}.json'): cnt[SRC[s]] += 1
            l = ' | '.join(c + [SRC[s]]) + '\n'
        buf.append(l)
flush()
print('확정', eps, '편', dict(cnt))
