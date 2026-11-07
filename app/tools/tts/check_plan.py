#!/usr/bin/python3
"""감정 계획 검사(폴란드어). python3 tools/tts/check_plan.py [편id...] — 조각을 이으면 es·es_f 와 같아야 한다."""
import json, sys, os, re
import ttslib as L
V, EP = L.V, L.EP
norm = lambda s: re.sub(r'[\s….,!?~]', '', s).lower()
ids = sys.argv[1:] or L.planned()
bad = 0
for ep in ids:
    P = json.load(open(f'{L.R}/data/tts/plan/{ep}.json', encoding='utf-8')); d = json.load(open(EP[ep], encoding='utf-8')); errs = []
    for k in d['speakers']:
        if k != 'A' and P.get('cast', {}).get(k) not in V['voices']:
            errs.append(f'cast {k}')
    for t in d['turns']:
        T = P['turns'].get(str(t['num']))
        if not T:
            errs.append(f"턴 {t['num']} 없음"); continue
        for segs, want in [(T['segs'], t['es'])] + ([(T.get('f', {}).get('segs') or [], t['es_f'])] if t.get('es_f') else []):
            if norm(''.join(s[-1] for s in segs)) != norm(want):
                errs.append(f"턴 {t['num']} 본문 다름: {segs} / {want}")
            errs += [f"턴 {t['num']} 감정 {s[0]}" for s in segs if s[0] not in V['emotions']]
    if errs:
        bad += 1; print(ep, *errs[:8], sep='\n  ')
print('검사', len(ids), '문제', bad)
