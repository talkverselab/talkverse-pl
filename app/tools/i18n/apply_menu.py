#!/usr/bin/env python3
"""uk 화면 문구 번역표(~/talkverse/_shared/menu: shared → app/pl 순)를 data/i18n/tr/<코드>.json 과 extra.json 에 반영. 그 뒤 pack_ui.py → script_publish.py --publish.
값이 "" 인 것(일부러 비움)과 표에 없는 문구는 지금 번역 그대로."""
import json, os
from pathlib import Path
R = Path(__file__).resolve().parents[2]
M = Path(os.path.expanduser('~/talkverse/_shared/menu'))
src = json.loads((R / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
S, T = set(src['s']), set(src['t'])
ex = json.loads((R / 'data/i18n/extra.json').read_text(encoding='utf-8'))
KEEP = {('ja', '소유격'), ('kk', '확인')}   # 이 앱 번역을 지킴(uk 12-04): 폴란드어 격 이름 生格 · 버튼 OK
for p in sorted((R / 'data/i18n/tr').glob('*.json')):
    c = p.stem
    if not (M / f'shared/{c}.json').exists(): print(c, '번역표 없음 — 건너뜀'); continue   # 12-13 새 7개 언어는 표가 없을 수 있다
    tab = json.loads((M / f'shared/{c}.json').read_text(encoding='utf-8'))
    tab.update(json.loads((M / f'app/pl/{c}.json').read_text(encoding='utf-8')))
    d = json.loads(p.read_text(encoding='utf-8'))
    n = 0
    for k, v in tab.items():
        if not v or (c, k) in KEEP: continue
        for part, ks in (('s', S), ('t', T)):
            if k in ks and d.setdefault(part, {}).get(k) != v:
                d[part][k] = v; n += 1
        if k.endswith('요일') and k in ex: continue   # 요일 키는 이 앱에서 좁은 칸의 약자로 쓴다 — extra.json 약자 유지
        if k in ex and ex[k].get(c) and ex[k][c] != v:
            ex[k][c] = v; n += 1
    p.write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(c, '바꿈', n, '표 밖', len([k for k in S | T if k not in tab]))
(R / 'data/i18n/extra.json').write_text(json.dumps(ex, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
