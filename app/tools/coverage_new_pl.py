#!/usr/bin/env python3
"""구간별 커버률 — 새 회화 확정본(data/review/new/final) + L0 자주 쓰는 문장이 절벽 구간 낱말을 얼마나 덮는가.
  python3 tools/coverage_new_pl.py  → data/review/new/coverage.json (진행률 페이지가 읽음)
낱말형 → 기본형 표는 저장소 밖(.local_tools/f2l.pkl), 없으면 data/cliff/form_lemma_pl.json(작은 표)."""
import csv, glob, json, os, pickle, re
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); T = os.path.dirname(R)
N = f'{R}/data/review/new'
pk = f'{T}/.local_tools/f2l.pkl'
f2l = pickle.load(open(pk, 'rb')) if os.path.exists(pk) else json.load(open(f'{T}/data/cliff/form_lemma_pl.json', encoding='utf-8'))
words = [r['word'] for r in csv.DictReader(open(f'{T}/data/cliff/pl_lemma_levels_20261201.csv', encoding='utf-8'))]
rank = {w: i + 1 for i, w in enumerate(words)}
BANDS = [('L0', 1, 116), ('L1', 117, 660), ('L2', 661, 1098), ('L3', 1099, 1912)]
lem = lambda t: {f2l.get(w, w) for w in re.findall(r'[a-ząćęłńóśźż]+', t.lower())}
def texts_new():
    for p in sorted(glob.glob(f'{N}/final/*.md')):
        for l in open(p, encoding='utf-8'):
            if re.match(r'\d+ \|', l):
                c = [x.strip() for x in l.split('|')]; yield c[2]
                if c[3] != '-': yield c[3]
def texts_l0():
    d = json.load(open(f'{R}/assets/data/sentences/pl_l0_sentences.json', encoding='utf-8'))
    def walk(x):
        if isinstance(x, dict):
            for k, v in x.items():
                if k in ('pl', 'pl_f', 'text', 'tx') and isinstance(v, str): yield v
                else: yield from walk(v)
        elif isinstance(x, list):
            for v in x: yield from walk(v)
    yield from walk(d)
seen_new = set().union(*map(lem, texts_new())); seen_l0 = set().union(*map(lem, texts_l0()))
out = {'episodes': len(glob.glob(f'{N}/final/*.md')), 'bands': []}
for name, a, b in BANDS:
    ws = words[a - 1:b]; n = sum(w in seen_new for w in ws); m = sum(w in seen_new or w in seen_l0 for w in ws)
    out['bands'].append({'band': name, 'words': len(ws), 'new': n, 'with_l0': m})
    print(f'{name} {len(ws)}개 · 새 회화 {n} ({n / len(ws):.0%}) · L0 문장 포함 {m} ({m / len(ws):.0%})')
json.dump(out, open(f'{N}/coverage.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
