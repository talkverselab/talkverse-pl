#!/usr/bin/env python3
"""회화 편마다 `free`(이용권 없이 열림)를 매긴다 — 무료 범위 12-03(전 언어 베트남어 방식, PAYWALL_SPEC §2):
L0 전부 · L1 절반 · L2~L4 다섯 편씩. 폴란드어 옛 회화는 단계 R0~R4 를 L0~L4 로 본다(R0 전부 · R1 절반 · R2·R3·R4 다섯 편씩).
무료 편은 주제(island)마다 고르게 — 주제를 돌아가며 한 편씩 뽑는다(편 id 순). 편 파일의 표시라 서버 원고(tools/script_publish.py)로 바꿀 수 있다.
  python3 tools/free_flags_pl.py"""
import glob, json, os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
tot = {}
for lv in ('R0', 'R1', 'R2', 'R3', 'R4'):
    by = {}
    for p in sorted(glob.glob(f'{R}/assets/data/dialogues/{lv}/*/*.json')): by.setdefault(os.path.basename(os.path.dirname(p)), []).append(p)
    n = sum(len(v) for v in by.values())
    quota = n if lv == 'R0' else (n + 1) // 2 if lv == 'R1' else min(5, n)
    order = []
    while any(by.values()):
        for k in sorted(by):
            if by[k]: order.append(by[k].pop(0))
    for i, p in enumerate(order):
        raw = open(p, encoding='utf-8').read(); d = json.loads(raw); d['free'] = i < quota
        new = json.dumps(d, ensure_ascii=False, indent=1) + '\n'
        if new != raw: open(p, 'w', encoding='utf-8').write(new)
    tot[lv] = f'{quota}/{n}'
print('무료/전체', tot)
