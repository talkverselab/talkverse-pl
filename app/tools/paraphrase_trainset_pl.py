#!/usr/bin/env python3
"""젬마 바꿔쓰기 학습셋 — 새 회화 50편의 밑글·젬마 변형·확정 문장을 한 줄(턴)씩 JSONL 로(uk 공지 12-03).
  python3 tools/paraphrase_trainset_pl.py → ../data/train/paraphrase/pl.jsonl (+ M6 ~/talkverse/train/paraphrase/pl.jsonl)
원본: data/review/new/draft(밑글) · gemma(변형) · picks.tsv(고른 것) · repair_reasons.tsv(고친 사유) · check_prompts(제미나이 2차에 보낸 문장) · check_log.tsv(반영)."""
import difflib, glob, json, os, re, shutil
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N = f'{R}/data/review/new'
strip = lambda s: re.sub(r'\s+', ' ', s).strip()
draft = {}
for p in sorted(glob.glob(f'{N}/draft/*.md')):
    for l in open(p, encoding='utf-8'):
        l = l.strip()
        if l.startswith('==='): ep = l.lstrip('= ').split('|')[0].strip()
        elif re.match(r'\d+ \|', l):
            c = [x.strip() for x in l.split('|')]
            draft[(ep, c[0])] = {'sp': c[1], 'pl': c[2], 'ko': c[4]}
final = {}
for p in sorted(glob.glob(f'{N}/final/*.md')):
    ep = os.path.basename(p)[:-3]
    for l in open(p, encoding='utf-8'):
        if re.match(r'\d+ \|', l):
            c = [x.strip() for x in l.split('|')]
            final[(ep, c[0])] = {'pl': c[2], 'pl_f': c[3], 'ko': c[4], 'src': {'젬마': 'g', '젬마+Claude': 'gc', '밑글': 'd'}[c[-1]]}
sent = {}   # 제미나이 2차에 보낸 문장(고치기 전)
for p in glob.glob(f'{N}/check_prompts/*.txt'):
    ep = None
    for l in open(p, encoding='utf-8'):
        l = l.strip()
        if l.startswith('==='): ep = l.lstrip('= ').split('|')[0].strip()
        elif ep and re.match(r'\d+ \|', l): c = [x.strip() for x in l.split('|')]; sent[(ep, c[0])] = c[2]
applied = {(r[0], r[1]): r[2] for r in (l.rstrip('\n').split('\t') for l in open(f'{N}/check_log.tsv', encoding='utf-8')) if len(r) > 3 and r[3].startswith('반영')}
why = {(r[0], r[1]): r[2] for r in (l.rstrip('\n').split('\t') for l in open(f'{N}/repair_reasons.tsv', encoding='utf-8')) if len(r) > 2 and not r[0].startswith('#')}
WHY = {'W': '말씨(구간 밖 낱말·속어) — 고쳐 씀', 'K': '핵심 표현·구간 낱말이 빠짐 — 고쳐 씀', 'P': '마침표 빠짐 — 붙여 씀'}
rows, cnt = [], {'g': 0, 'gc': 0, 'd': 0, 'dropped': 0}
for (ep, n), f in final.items():
    b = draft[(ep, n)]
    gp = f'{N}/gemma/{ep}.json'
    var = json.load(open(gp, encoding='utf-8')).get(n) if os.path.exists(gp) else None
    s = f['src']; cnt[s] += 1
    dropped = []
    for v in var or []:
        if strip(v) == strip(f['pl']): continue
        if strip(v) == strip(b['pl']): w = '밑글과 같음(바꿔 쓰지 않음)'
        elif s == 'gc': w = WHY.get(why.get((ep, n), ''), '고쳐 씀(사유 기록 없음)')
        elif s == 'd': w = '쓸 수 없는 변형(뜻 달라짐·비문) — 밑글을 씀'
        else: w = '다른 변형을 고름(버린 사유 기록 없음)'
        dropped.append({'text': v, 'why': w})
    cnt['dropped'] += len(dropped)
    row = {'lang': 'pl', 'dialogue': ep, 'turn': int(n), 'level': ep[:2], 'speaker': b['sp'], 'base': b['pl'], 'ko': f['ko'], 'variants': var,
           'final': f['pl'], 'source': s, 'dropped': dropped, 'model': 'gemma4:31b-it-qat', 'date': '2026-12-03'}
    if s == 'gc' and var: row['edited_from'] = max(var, key=lambda v: difflib.SequenceMatcher(None, v, f['pl']).ratio())   # 고치기 전 변형(확정문과 가장 가까운 쪽)
    if f['pl_f'] != '-': row['final_f'] = f['pl_f']
    if (ep, n) in applied and (ep, n) in sent and strip(sent[(ep, n)]) != strip(f['pl']): row['review'] = sent[(ep, n)]
    if (ep, n) in applied: row['review_note'] = applied[(ep, n)]   # 제미나이 지적(고치기 전 문장을 못 찾은 줄은 이것만)
    rows.append(row)
out = os.path.join(os.path.dirname(R), 'data/train/paraphrase/pl.jsonl')
open(out, 'w', encoding='utf-8').write(''.join(json.dumps(r, ensure_ascii=False) + '\n' for r in rows))
shutil.copy(out, os.path.expanduser('~/talkverse/train/paraphrase/pl.jsonl'))
print(len(rows), '줄', cnt, '검수로 고친 줄', sum('review' in r for r in rows), '변형 없음', sum(r['variants'] is None for r in rows))
