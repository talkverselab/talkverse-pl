#!/usr/bin/env python3
"""화면 문구 번역 묶음 만들기 — data/i18n/tr/<코드>.json(번역 원고) → assets/data/i18n/<코드>.json(앱·서버 원고).

  python3 tools/i18n/pack_ui.py          # 검사하고 묶음을 쓴다

검사: 원본(data/i18n/ui_src.json)에 없는 키는 버리고, 자리표가 원문과 다른 문장·틀과 한글이 남은 번역은 빼고 알린다(앱에서는 옛 사전이나 한국어로 나온다).
묶음 형식 {"s": {한국어: 번역}, "t": [[한국어 틀, 번역 틀]]} — 틀은 긴 것부터(먼저 맞는 것을 쓴다).
새 문구가 생기면 tools/i18n/extract_ui.py → 빠진 키만 번역해 tr/<코드>.json 에 더함 → 이 도구 → tools/script_publish.py --publish.
(베트남어앱 tools/i18n/pack_ui.py 를 옮김, 2026-12-03)
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')


def main():
    src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
    EXTRA = json.loads((ROOT / 'data/i18n/extra.json').read_text(encoding='utf-8'))   # 코드 식 안에 있어 뽑히지 않는 문구 {한국어: {코드: 번역}}
    S, T = set(src['s']), set(src['t'])
    out_dir = ROOT / 'assets/data/i18n'
    out_dir.mkdir(parents=True, exist_ok=True)
    for p in sorted(glob.glob(str(ROOT / 'data/i18n/tr/*.json'))):
        code = Path(p).stem
        d = json.loads(Path(p).read_text(encoding='utf-8'))
        s, han, badp = {}, 0, 0
        for k, v in d.get('s', {}).items():
            if k not in S or not v or v == k: continue
            if len(k) == 1: continue   # 한 글자 문구는 뜻이 여럿이라 잘못 옮겨지기 쉽다 — 필요한 것은 extra.json 에 손으로(요일 약자는 「월요일」… 키)
            if HAN.search(v): han += 1; continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)): badp += 1; continue   # trf 틀이 문장(s)에 들어 있다
            s[k] = v
        for ko, m in EXTRA.items():
            if m.get(code): s[ko] = m[code]
        t, bad = [], 0
        for k, v in d.get('t', {}).items():
            if k not in T or not v: continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)) or HAN.search(v):
                bad += 1; continue
            t.append([k, v])
        t.sort(key=lambda x: -len(PH.sub('', x[0])))
        (out_dir / f'{code}.json').write_text(json.dumps({'s': s, 't': t}, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
        print(f'{code}: 문장 {len(s)}/{len(S)} · 틀 {len(t)}/{len(T)} · 자리표가 달라 뺀 것 {badp + bad} · 한글 남아 뺀 문장 {han}')


if __name__ == '__main__':
    main()
