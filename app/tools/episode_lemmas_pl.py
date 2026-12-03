#!/usr/bin/env python3
"""회화 편(assets/data/dialogues/R0~R4/**.json) 턴마다 `lemmas` = [[표면형, 기본형, ""]] 를 채운다 — 회화 앞 「새 단어」·낱말 칩용(12-03, vi 체크리스트 2-4).
기본형이 절벽 낱말 표(assets/data/freq/cliff_words_pl.csv, 뜻이 있는 것)의 L1 이상에 있는 낱말만 싣는다. 여성판(es_f)에만 나오는 꼴은 싣지 않는다.
꼴 → 기본형 표는 저장소 밖 .local_tools/f2l.pkl(형태 사전에서 만든 것). 대사를 고치면 다시 돌리고 tools/script_publish.py 로 올린다.
  python3 tools/episode_lemmas_pl.py"""
import csv, glob, json, os, pickle, re
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
f2l = pickle.load(open(f'{R}/../.local_tools/f2l.pkl', 'rb'))
# L0(내부 R1·R2 — 자주 쓰는 문장으로 이미 배우는 낱말)와 두 글자 이하 꼴은 뺀다: 칩·빈칸 문제·새 단어에 기능어가 끼지 않게
cliff = {r['word'].lower() for r in csv.DictReader(open(f'{R}/assets/data/freq/cliff_words_pl.csv', encoding='utf-8')) if r['ko'].strip() and r['region'] not in ('R1', 'R2')}
n = files = 0
for p in sorted(glob.glob(f'{R}/assets/data/dialogues/R[0-4]/*/*.json')):
    raw = open(p, encoding='utf-8').read(); d = json.loads(raw)
    for t in d['turns']:
        out, seen = [], set()
        for w in re.findall(r'[A-Za-zĄĆĘŁŃÓŚŹŻąćęłńóśźż]+', re.sub(r'\{[a-z_]+\}', ' ', t.get('es', ''))):
            base = f2l.get(w.lower(), w.lower())
            if len(w) >= 3 and base in cliff and base not in seen:
                seen.add(base); out.append([w, base, ''])
        t['lemmas'] = out; n += len(out)
    new = json.dumps(d, ensure_ascii=False, indent=1) + '\n'
    if new != raw: open(p, 'w', encoding='utf-8').write(new); files += 1
print('편', len(glob.glob(f'{R}/assets/data/dialogues/R[0-4]/*/*.json')), '고친 파일', files, '낱말 칸', n)
