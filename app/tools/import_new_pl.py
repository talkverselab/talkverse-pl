#!/usr/bin/env python3
"""새 회화 확정본(data/review/new/final/<편>.md) → 앱 회화 파일 assets/data/dialogues/R<레벨>/<주제>/<id>.json.
  python3 tools/import_new_pl.py   (다시 돌리면 덮어쓴다 — 리뷰에서 고친 줄을 다시 반영할 때도 이것)
그 뒤: python3 tools/check_dialogues.py → tools/free_flags_pl.py → tools/usage_catalog_pl.py → tools/script_publish.py --publish
· id = r<레벨>_<주제>_n<번호>(새 회화는 n). L1 → R1 짧은 회화, L2 → R2 긴 회화. 학습자 이름 Alex → {name}.
· 주제는 제목·장면의 낱말로 고른다(TOPIC), 독음은 tools/rd_pl.py, 낱말 칩(lemmas)은 낱말표에 있는 L0 밖 기본형."""
import csv, glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, f'{R}/tools')
from rd_pl import to_rd
N = f'{R}/data/review/new'
TOPIC = [('love', '좋아한다|고백|데이트|썸|연애|사랑|남자친구|여자친구|키스|설레|소개팅|첫눈|애인|질투|꽃|선물|마음|손을|헤어|사귀|반했|보고 싶'),
         ('travel', '기차|호텔|공항|여행|호스텔|버스|트램|표를|관광|박물관|길을'),
         ('work', '회사|직장|면접|상사|동료|회의|출근|사무실'),
         ('study', '수업|교수|시험|학교|과제|도서관|강의|언어교류|폴란드어 수업'),
         ('life', '가게|카페|식당|주문|이웃|집|마트|시장|빵집|택배|병원|약국|미용실|세탁|엘리베이터|건물|룸메이트|수리|옷|치수|수프')]
EMOJI = {'love': '💘', 'travel': '🧳', 'work': '💼', 'study': '📚', 'life': '🏠', 'friends': '🤝'}
f2l = json.load(open(f'{R}/../data/cliff/form_lemma_pl.json', encoding='utf-8'))['map']
rank = {r['word']: int(r['rank']) for r in csv.DictReader(open(f'{R}/../data/cliff/pl_lemma_levels_20261201.csv', encoding='utf-8'))}
vocab = {r['word'].lower() for r in csv.DictReader(open(f'{R}/assets/data/freq/lang_es_top.csv', encoding='utf-8'))}
name = lambda s: re.sub(r'(?<![A-Za-z])Alex(a|em|owi|ie|u)?(?![A-Za-ząćęłńóśźż])', '{name}', s)   # 뒤에 한글 조사가 붙어도 바꾼다


def rd(s):
    return '{name}'.join(to_rd(x) if x.strip() else x for x in s.split('{name}'))


def lemmas(s):
    out, seen = [], set()
    for w in re.findall(r"[^\W\d_]+", s.replace('{name}', ' ')):
        b = f2l.get(w.lower())
        if not b or b in seen or rank.get(b, 99999) <= 116 or b not in vocab: continue
        seen.add(b); out.append([w, b, ''])
    return out


made, n_by = [], {}
for old in glob.glob(f'{R}/assets/data/dialogues/R*/*/r?_*_n??.json'): os.remove(old)
for p in sorted(glob.glob(f'{N}/final/*.md')):
    ep = os.path.basename(p)[:-3]; lv = 'R' + ep[1]; turns = []; head = None
    for l in open(p, encoding='utf-8'):
        l = l.strip()
        if l.startswith('==='): head = [x.strip() for x in l.lstrip('= ').split('|')]
        elif re.match(r'\d+ \|', l):
            c = [x.strip() for x in l.split('|')]
            es, es_f, ko, key = name(c[2]), name(c[3]), name(c[4]), c[5]
            t = {'num': int(c[0]), 'speaker': c[1], 'es': es, 'rd': rd(es), 'ko': ko, 'note': '' if key == '-' else name(key),
                 'tags': ['gender_m'] if es_f != '-' else [], 'twist': False, 'flags': [], 'emotion': c[6].replace('emotion=', ''), 'lemmas': lemmas(es)}
            if es_f != '-': t['es_f'] = es_f; t['rd_f'] = rd(es_f)
            turns.append(t)
    title, scene, b = head[1], name(head[2]), head[3]
    text = title + ' ' + scene
    isl = next((k for k, pat in TOPIC if re.search(pat, text)), 'friends')
    formal = any(re.search(r'\b(pan|pani|pana|panu|panią|państwo)\b', t['es'], re.I) for t in turns)
    keys = [t['note'].split('=')[0].strip() for t in turns if t['note']]
    n_by[(lv, isl)] = n_by.get((lv, isl), 0) + 1
    d = {'id': f'{lv.lower()}_{isl}_n{n_by[(lv, isl)]:02d}', 'level': lv, 'island': isl, 'kind': 'short' if lv == 'R1' else 'long', 'title': title, 'emoji': EMOJI[isl],
         'scene': scene, 'speakers': {'A': '{name}', 'B': b}, 'register': '존댓말(pan/pani)' if formal else ('반말(썸)' if isl == 'love' else '반말(친구)'),
         'twist_type': 'emotion', 'purpose': ['daily'], 'domain': [isl], 'goal': '표현: ' + ' · '.join(keys[:3]), 'expressions': [k.lower() for k in keys],
         'inflect': [], 'turns': turns, 'region': 'Kraków', 'variant': 'pl_PL', 'free': False, 'src': ep}   # 글쓴이 표시는 앱 자료에 넣지 않는다(M6 ~/talkverse/train/written_by/pl.tsv 에만)
    dst = f'{R}/assets/data/dialogues/{lv}/{isl}'
    os.makedirs(dst, exist_ok=True)
    json.dump(d, open(f"{dst}/{d['id']}.json", 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    made.append((ep, d['id'], title, d['register']))
for m in made: print(*m, sep='\t')
print(len(made), '편', n_by)
