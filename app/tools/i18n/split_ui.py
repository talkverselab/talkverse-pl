#!/usr/bin/env python3
"""번역할 몫 나누기·합치기 — 이미 있는 번역은 다시 번역하지 않는다(uk 12-03: 베트남어앱과 문구가 같은 것은 거기서 가져옴).

  python3 tools/i18n/split_ui.py         # 언어마다 data/i18n/todo/<코드>.json(아직 번역 없는 문장·틀 목록)을 쓰고,
                                         # data/i18n/part/<코드>.json(새로 번역한 것)이 있으면 합쳐 data/i18n/tr/<코드>.json 을 쓴다
이미 있는 번역 = ① data/i18n/tr/<코드>.json(앞서 합친 것) ② data/i18n/seed/<코드>.json(옛 사전 en·ja) ③ 베트남어앱 ~/talkverse/vi/data/i18n/tr/<코드>.json(있을 때만, 읽기만).
빈 값("")도 「번역하지 않기로 한 것」이라 있는 것으로 본다.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
I = ROOT / 'data/i18n'
VI = Path.home() / 'talkverse/vi/data/i18n/tr'
CODES = 'en ja zh-Hant es vi th id ms fil my km lo hi uz kk mn pt de fr it nl zh-Hans ru tr hu el ar fa'.split()   # 12-13 7개 더함(폴란드어는 가르치는 말)


def load(p):
    return json.loads(p.read_text(encoding='utf-8')) if p.exists() else {}


def main():
    src = load(I / 'ui_src.json')
    (I / 'todo').mkdir(exist_ok=True); (I / 'tr').mkdir(exist_ok=True)
    for c in CODES:
        have = {'s': {}, 't': {}}
        v = load(VI / f'{c}.json')
        for k in ('s', 't'): have[k].update({a: b for a, b in v.get(k, {}).items() if b})
        have['s'].update(load(I / 'seed' / f'{c}.json'))
        for q in (I / 'tr' / f'{c}.json', I / 'part' / f'{c}.json'):
            d = load(q)
            for k in ('s', 't'): have[k].update(d.get(k, {}))
        out = {k: {a: have[k][a] for a in src[k] if a in have[k]} for k in ('s', 't')}
        todo = {k: [a for a in src[k] if a not in have[k]] for k in ('s', 't')}
        (I / 'tr' / f'{c}.json').write_text(json.dumps(out, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        (I / 'todo' / f'{c}.json').write_text(json.dumps(todo, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f"{c}: 있음 {len(out['s'])}+{len(out['t'])} · 남음 {len(todo['s'])}+{len(todo['t'])}")


if __name__ == '__main__':
    sys.exit(main())
