#!/usr/bin/env python3
"""새 회화(L1 20편×8턴 · L2 30편×12턴)를 Gemini 가 쓰게 하는 요청문을 만든다(사용자 12-02 pl 창: Gemini 가 쓰고 Claude 가 검토).
  python3 tools/gemini_write_pl.py      → data/review/new/prompts/<L1|L2>_b<묶음>.txt (묶음 = 5편)
구간은 tools/progress_pl.py 와 같은 값(임시 모집단 5,000). 요청문은 짧게: 누가 어디서 주고받는 글 · 턴 수 · 재미 · 넣을 낱말.
보내기: GEMINI_CDP_PORT=9249 /usr/bin/python3 tools/gemini_send.py <요청문> data/review/new/out/<이름>.md"""
import csv, json, os, re
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ENDS = {'L0': 116, 'L1': 660, 'L2': 1098}
DROP = set('kurwa pieprzyć gówno seks dupa pierdolić dupek narkotyk dziwka jebać suka sukinsyn chuj cholera zabić śmierć'.split())
words = [r['word'] for r in csv.DictReader(open(f'{R}/../data/cliff/pl_lemma_levels_20261201.csv', encoding='utf-8'))]
f2l = json.load(open(f'{R}/../data/cliff/form_lemma_pl.json', encoding='utf-8'))['map']
seen = {f2l.get(w) for s in json.load(open(f'{R}/assets/data/sentences/pl_l0_sentences.json', encoding='utf-8'))['sentences'] for w in re.findall(r'[a-ząćęłńóśźż]+', s['pl'].lower())}
PLAN = [('L1', 117, 660, 4, 8, 6, '짧은 채팅(랜덤 챗방, 언어교류 앱, SNS 댓글·메시지, 친구 문자 가운데 편마다 다르게)', 'L0'),
        ('L2', 661, 1098, 6, 12, 8, '연애 위주의 긴 채팅이나 마주 보고 하는 대화(썸, 첫 데이트 약속, 고백, 오해와 화해, 친구의 연애 상담 등 편마다 다르게)', 'L1')]
for lv, a, b, nb, turns, per, form, prev in PLAN:
    pool = [w for w in words[a - 1:b] if w not in DROP and w not in seen]
    size = -(-len(pool) // nb)
    # 빈도순으로 번갈아 나눠 묶음마다 쉬운 낱말과 덜 쉬운 낱말이 섞이게
    for k in range(nb):
        mine = pool[k::nb]
        known = ' '.join(words[:ENDS[lv]])
        txt = f"""너는 크라쿠프에서 나고 자란 20대 작가다. 한국인이 폴란드어를 배우는 앱에 넣을 회화 5편을 폴란드어로 써 줘.

- 형식: {form}. A = 한국인 학습자 Jimin(지민 — 이름은 격 변화 없이 Jimin 그대로), B = 폴란드 사람(편마다 이름·관계를 정해 줘).
- 한 편은 꼭 {turns}턴(A·B 가 번갈아, 한 턴 1~2문장). 폴란드 20대가 지금 실제로 쓰는 자연스러운 구어.
- 회화 공부가 재밌도록 편마다 반전이나 심쿵 포인트가 있는 다양한 상황으로. 12세 이상 수위, 실존 브랜드·인물 금지.
- 넣을 낱말: 아래 「새 낱말」에서 편마다 {per}개 이상 골라 자연스럽게 쓴다(다섯 편에 골고루, 억지로 넣지 않는다).
- 나머지 낱말은 되도록 「아는 낱말」 안에서(기본형 목록 — 격·인칭·시제는 자유롭게 바꿔 쓴다). 장면에 꼭 필요한 낱말은 밖이어도 된다.
- 문법 정확히(격, 동사 상, 성 일치). A 가 남자인지 여자인지에 따라 달라지는 턴은 남성판을 쓰고 여성판을 따로 적는다(안 달라지면 -).

답은 설명 없이 코드 블록 하나에, 편마다 이 형식으로만:
=== {lv}-b{k + 1}-1 | 한국어 제목 | 한국어 장면 한 줄(누가 어디서 무엇으로) | B 이름
1 | A | 폴란드어(남성판) | 여성판 또는 - | 한국어 | 핵심 낱말 하나 = 뜻 | emotion=값
2 | B | ...
(emotion 값: neutral polite cheerful amused teasing excited surprised annoyed sad worried flustered shy gentle 중 하나. 편 번호는 {lv}-b{k + 1}-1 ~ {lv}-b{k + 1}-5)

새 낱말: {' '.join(mine)}

아는 낱말: {known}
"""
        open(f'{R}/data/review/new/prompts/{lv}_b{k + 1}.txt', 'w', encoding='utf-8').write(txt)
    print(lv, '새 낱말 풀', len(pool), '묶음', nb, '묶음당', size)
