#!/usr/bin/env python3
"""학습 자료 뜻풀이 번역 원고 → 서버 묶음.

  python3 tools/i18n/pack_content.py            # 묶음만 만들어 수를 본다(build/i18n_content/<코드>.json)
  python3 tools/i18n/pack_content.py --upload   # 서버 script/pl/i18n_content/<코드>.json 에 올린다

원고 = data/i18n/content_tr/<코드>/*.json {한국어: 번역}. 앱(lib/core/ui_lang.dart)은 고른 언어의 묶음만 받아
화면 문구 묶음 뒤에 얹는다. 그래서 화면 문구와 같은 키는 뺀다(화면 문구가 이긴다).
`{name}` 이 든 문장은 앱이 이름을 넣은 뒤에 그리므로 틀(t)로 보낸다.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[^{}]*\}')


# lib/widgets/word_anatomy_sheet.dart 의 cases 와 같아야 한다
CASES = re.findall(r"\('(\w+)', '([^']+)', '([^']+)'\),", (ROOT / 'lib/widgets/word_anatomy_sheet.dart').read_text(encoding='utf-8'))


def ph_key(x):
    # {낱말|번호} 색칠 표시는 안의 낱말이 번역되므로 번호만 견준다
    return '|' + x.rsplit('|', 1)[1] if '|' in x else x


def main():
    ui = set(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s'])
    import csv
    words = {r[2] for r in csv.reader((ROOT / 'assets/data/freq/cliff_words_pl.csv').open(encoding='utf-8')) if len(r) > 2}
    words |= {w.get('ko', '') for w in json.loads((ROOT / 'assets/data/freq/conv_words_pl.json').read_text(encoding='utf-8'))['words']}
    # 숫자로 시작하는 회화 메모·제목(앞에 붙는 글자, 글)
    lead = set()
    for p in (ROOT / 'assets/data/dialogues').rglob('*.json'):
        ep = json.loads(p.read_text(encoding='utf-8'))
        if not isinstance(ep.get('turns'), list): continue
        if ep['title'][:1].isdigit(): lead.add((ep['emoji'], ep['title']))
        lead |= {(pre, t['note']) for t in ep['turns'] if (t.get('note') or '')[:1].isdigit() for pre in '💡✎'}
    # 뜻이 화면에 나오는 낱말 전부 (낱말, 한국어 뜻) — 회화 칩·주제별 단어·퀴즈·카드가 쓰는 표까지(12-26)
    pairs = {(r[1], r[2]) for r in list(csv.reader((ROOT / 'assets/data/freq/cliff_words_pl.csv').open(encoding='utf-8')))[1:] if len(r) > 2}
    pairs |= {(r[1], r[4]) for r in list(csv.reader((ROOT / 'assets/data/freq/lang_es_top.csv').open(encoding='utf-8')))[1:] if len(r) > 4}
    pairs |= {(w['word'], w.get('ko', '')) for w in json.loads((ROOT / 'assets/data/freq/conv_words_pl.json').read_text(encoding='utf-8'))['words']}
    pairs |= {(w['tx'], w['ko']) for th in json.loads((ROOT / 'assets/data/vocab/travel_words.json').read_text(encoding='utf-8'))['themes'] for sec in th['sections'] for w in sec['words']}
    pairs = {(w, k) for w, k in pairs if HAN.search(k)}
    words |= {k for _, k in pairs}
    # 한국어 뜻이 같은 다른 낱말(동음이의어)은 「낱말|뜻」 열쇠로 따로 싣는다 — {"낱말|뜻": {코드: 번역}}
    fix_p = ROOT / 'data/i18n/word_fix.json'
    word_fix = json.loads(fix_p.read_text(encoding='utf-8')) if fix_p.exists() else {}
    out_dir = ROOT / 'build/i18n_content'
    out_dir.mkdir(parents=True, exist_ok=True)
    for d in sorted((ROOT / 'data/i18n/content_tr').iterdir()):
        if not d.is_dir(): continue
        only = [a for a in sys.argv[1:] if not a.startswith('--')]
        if only and d.name not in only: continue
        n_chunks = len(list((ROOT / 'data/i18n/content_chunks').glob('c*.json')))
        if len(list(d.glob('c*.json'))) < n_chunks:   # 번역 중인 언어는 싸지도 올리지도 않는다
            print(f'{d.name}: 묶음 {len(list(d.glob("c*.json")))}/{n_chunks} — 건너뜀'); continue
        s, t, c, empty, han, ph = {}, [], {}, 0, 0, 0
        for p in sorted(d.glob('*.json')):
            for ko, tr in json.loads(p.read_text(encoding='utf-8')).items():
                if ko in ui:
                    # 화면 문구가 이긴다. 다만 낱말 뜻은 따로 실어 낱말 화면에서만 쓴다(「나」= Me / I)
                    if ko in words and tr and not HAN.search(tr): c[ko] = tr
                    continue
                if not tr: empty += 1; continue
                if HAN.search(PH.sub('', tr)): han += 1; continue
                kph = [x for x in PH.findall(ko) if '|' not in x] if '|' not in tr else PH.findall(ko)   # 색칠 표시 {글자|번호} 는 번역문에서 빼도 된다
                ka, ta = list(map(ph_key, kph)), list(map(ph_key, PH.findall(tr)))
                # 색칠 표시는 같은 번호가 둘로 나뉘어도 된다(독일어 분리 동사 「habe … gewartet」) — 번호 집합만 견준다
                if sorted(x for x in ka if not x.startswith('|')) != sorted(x for x in ta if not x.startswith('|')) \
                        or {x for x in ka if x.startswith('|')} != {x for x in ta if x.startswith('|')}: ph += 1; continue
                if '{name}' in ko:
                    t.append([ko.replace('{name}', '{0}'), tr.replace('{name}', '{0}')])
                else:
                    s[ko] = tr
        # 깔린 앱(빌드 26까지)은 앞에 그림 글자를 붙인 글이 숫자로 시작하거나 여러 조각을 이으면 못 옮긴다 — 화면에 그리는 꼴 그대로도 싣는다(12-26)
        uitr = json.loads((ROOT / f'assets/data/i18n/{d.name}.json').read_text(encoding='utf-8'))['s']
        for pre, ko in lead:
            if ko in s: s[f'{pre} {ko}'] = f'{pre} {s[ko]}'
        for pl, a, b in CASES:
            s[f'{pl} · {a} {b}'] = f'{pl} · {uitr[a]} {uitr[b]}'
        for k, v in word_fix.items():
            if v.get(d.name): c[k] = v[d.name]
        # 낱말 뜻 자리에 화면 문구(회사 = Office)나 영어가 나오지 않는지 — 앱의 trWord 와 같은 차례로 찾아 원고와 견준다
        src = {}
        for p in sorted(d.glob('*.json')): src.update(json.loads(p.read_text(encoding='utf-8')))
        bad = []
        for w, k in sorted(pairs):
            want = word_fix.get(f'{w}|{k}', {}).get(d.name) or src.get(k)
            got = c.get(f'{w}|{k}') or c.get(k) or s.get(k)
            if not got or got != want: bad.append((w, k, got, want))
        if bad: sys.exit(f'{d.name}: 낱말 뜻이 화면에 다르게 나옴 {len(bad)}개 {bad[:20]}')
        f = out_dir / f'{d.name}.json'
        f.write_text(json.dumps({'s': s, 't': t, 'c': c}, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
        print(f'{d.name}: 문장 {len(s)} · 겹친 낱말 뜻 {len(c)} · 이름 틀 {len(t)} · 빈 값 {empty} · 한글 남아 뺌 {han} · 자리표 달라 뺌 {ph} · {f.stat().st_size // 1024}KB')
        if '--upload' in sys.argv:
            r = subprocess.run(['npx', '-y', 'wrangler@4', 'r2', 'object', 'put', f'talkverse-art/script/pl/i18n_content/{d.name}.json', '--file', str(f),
                                '--content-type', 'application/json; charset=utf-8', '--remote'], cwd=ROOT, capture_output=True, text=True)
            if r.returncode != 0: sys.exit(f'올리기 실패 {d.name}\n{r.stdout[-300:]}{r.stderr[-300:]}')
            print('  올림')


if __name__ == '__main__':
    main()
