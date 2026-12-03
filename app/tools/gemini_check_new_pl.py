#!/usr/bin/env python3
"""확정본(data/review/new/final/<편>.md)을 Gemini 검수 요청문으로 만든다 — 한 편에 하나.
  python3 tools/gemini_check_new_pl.py → data/review/new/check_prompts/<편>.txt (답은 data/review/new/check/<편>.md)
보내기: GEMINI_CDP_PORT=9249 GEMINI_ALLOW_AUTO=1 GEMINI_NEED='###' /usr/bin/python3 tools/gemini_send.py <요청문> <답>"""
import glob, os, re
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N = f'{R}/data/review/new'
os.makedirs(f'{N}/check_prompts', exist_ok=True)
for p in sorted(glob.glob(f'{N}/final/*.md')):
    e = os.path.basename(p)[:-3]; rows = []; head = ''
    for l in open(p, encoding='utf-8'):
        if l.startswith('==='): head = l.strip()
        elif re.match(r'\d+ \|', l):
            c = [x.strip() for x in l.split('|')]
            rows.append(f"{c[0]} | {c[1]} | {c[2]}" + (f" | (여성 화자판) {c[3]}" if c[3] != '-' else '') + f" | {c[4]}")
    open(f'{N}/check_prompts/{e}.txt', 'w', encoding='utf-8').write(f"""너는 폴란드어 원어민 교정자다. 아래는 폴란드어 학습 앱에 넣을 짧은 회화 한 편이다(A = 외국인 학습자 Alex, 남성. 여성 화자판이 따로 적힌 줄은 A 가 여성일 때의 문장이다. B = 폴란드 사람). 학습자가 듣고 그대로 따라 말할 문장이라 틀린 문장이 있으면 안 된다.

줄마다 살펴서 문제가 있는 줄만 알려 줘: ① 틀린 문법(격·성·수·동사 상·어순) ② 원어민이 실제로 그렇게 말하지 않는 어색한 표현 ③ 폴란드어가 아닌 글자나 다른 언어가 섞인 곳 ④ 한국어 뜻이 폴란드어와 다른 곳 ⑤ 앞뒤 줄과 말이 안 이어지는 곳. 말투는 20대의 편한 구어다 — 구어라서 생기는 생략은 문제가 아니다. 취향 차이는 적지 않는다.

답은 설명 없이 이 형식으로만:
### {e}
턴 번호 | 문제 종류(①~⑤) | 무엇이 문제인지 한국어 한 줄 | 고친 폴란드어 문장
(문제가 없으면 「### {e}」 다음 줄에 「문제 없음」만)

{head}
""" + '\n'.join(rows) + '\n')
print(len(glob.glob(f'{N}/check_prompts/*.txt')), '개')
