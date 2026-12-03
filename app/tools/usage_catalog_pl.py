#!/usr/bin/env python3
"""화면 열람 기록의 화면 목록을 tool/usage_catalog.json 으로 내보낸다(USAGE_LOG.md §앱 5).
  python3 tools/usage_catalog_pl.py [빌드 번호]
화면 ID 와 tier 는 앱과 같은 기준 — lib/services/usage.dart(ID) · lib/data/entitlement.dart(잠금) · assets/curriculum_pl.json.
  회화: 편 id, 유료 = 편 파일의 free 가 아닌 편(12-03: L0 전부 · L1 절반 · L2~L4 다섯 편씩 무료). 언어감각: sense/<회 id>, 유료 = freeSenseLevels 뒤의 급.
  자주 쓰는 문장: l0/day<일차>(20문장씩), 무료.
  문법: grammar/step<번호>, 유료 = freeSteps 뒤의 스텝(내용 있는 스텝만).
편·회차·스텝이 늘거나 무료 범위가 바뀌면 다시 내보내고 uk 세션에 알린다(올리기는 uk)."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A = f'{R}/assets'
J = lambda p: json.load(open(f'{A}/{p}', encoding='utf-8'))
pages = []
add = lambda page, tier, title: pages.append({'page': page, 'tier': tier, 'title': title})
cur = J('curriculum_pl.json')

eps = {}
for f in glob.glob(f'{A}/data/dialogues/R*/*/*.json'):
    d = json.load(open(f, encoding='utf-8')); eps[d['id']] = d
done = set()
for s in cur['stages']:
    for i in s['dialogueIds']:
        if i in eps:
            add(i, 'free' if eps[i].get('free', i[:2] == 'r0') else 'pro', eps[i].get('title', i)); done.add(i)
for i in sorted(set(eps) - done):  # 단계에 없는 편 = 앱 기본(R0·R1 무료)
    add(i, 'free' if eps[i].get('free', i[:2] == 'r0') else 'pro', eps[i].get('title', i))

# GrammarContent.visibleSense 와 같은 기준으로 내용 없는 회·급은 뺀다
def filled(l):
    if l.get('open') is not None or l.get('sentences'): return True
    return any((bool(p['sentences']) if isinstance(p.get('sentences'), list) else p.get('tip') is not None) for p in l.get('points') or [])
levels = [lv for lv in J('data/grammar/sense_course.json')['levels'] if any(filled(l) for l in lv.get('lessons', []))]
for k, lv in enumerate(levels):
    for l in lv['lessons']:
        if filled(l) and l.get('open') is None:
            add(f"sense/{l['id']}", 'free' if k < cur['freeSenseLevels'] else 'pro', f"S{lv['id'][1:]} {l.get('title', '')}".strip())

k = 0
for s in J('data/grammar/steps.json')['steps']:
    p = f"{A}/data/{s['file']}"
    if not os.path.exists(p): continue
    d = json.load(open(p, encoding='utf-8'))
    if not d.get('patterns'): continue
    add(f"grammar/step{d.get('lesson', s['step'])}", 'free' if k < cur['freeSteps'] else 'pro', d.get('title', '')); k += 1

n = len(J('data/sentences/pl_l0_sentences.json')['sentences'])
for dd in range(1, -(-n // 20) + 1):
    add(f'l0/day{dd}', 'free', f'L0 자주 쓰는 문장 {dd}일차')

ok = re.compile(r'^[\w./:#-]{1,120}$', re.A)
assert not [p for p in pages if not ok.match(p['page'])]
assert len({p['page'] for p in pages}) == len(pages), '겹치는 화면 ID'
out = {'pages': pages}
if len(sys.argv) > 1: out = {'build': int(sys.argv[1]), **out}
os.makedirs(f'{R}/tool', exist_ok=True)
json.dump(out, open(f'{R}/tool/usage_catalog.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('화면', len(pages), {t: sum(p['tier'] == t for p in pages) for t in ('free', 'pro')})
