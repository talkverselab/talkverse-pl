#!/usr/bin/env python3
"""학습 자료 뜻풀이 뽑기 — assets/data 의 한국어 뜻풀이·설명을 번역 원본 `data/i18n/content_src/<갈래>.json` 으로.

  python3 tools/i18n/extract_content.py

· 갈래 차례 = 배우는 차례(L0 문장 → 문법 → 단어 → 회화). 앞 갈래에 나온 문장은 뒤 갈래에서 뺀다.
· 한글 독음(rd·rd_f)·도구 메모(_meta·status 등)는 뽑지 않는다.
· 항목 = {"ko": 한국어, "pl": 같은 칸의 폴란드어(있으면 — 번역할 때 뜻을 잡는 데 쓴다)}.
· 번역 원고 data/i18n/content_tr/<코드>/<묶음>.json {한국어: 번역} → tools/i18n/pack_content.py 가 서버 묶음으로.
· 번역 묶음 data/i18n/content_chunks/c<번호>.json(약 700문장씩, 저장소에 넣지 않음)도 같이 만든다.
"""
import csv
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / 'assets/data'
HAN = re.compile('[가-힣]')
PL = re.compile('[a-zA-ZąćęłńóśźżĄĆĘŁŃÓŚŹŻ]')
SKIP = {'rd', 'rd_f', '_meta', 'status', 'gender', 'gender_variant', 'l0_words', 'unit', 'description', 'label', 'rules', 'id', 'version'}
CTX = ('es', 'es_f', 'tx', 'tl', 'pl', 'pl_f', 'word', 'text')
AREAS = ['sentences', 'grammar', 'vocab', 'freq', 'dialogues']
CHUNK = 700


def walk(o, out, key=''):
    if isinstance(o, dict):
        ctx = next((o[k] for k in CTX if isinstance(o.get(k), str) and PL.search(o[k]) and not HAN.search(o[k])), '')
        for k, v in o.items():
            if k in SKIP: continue
            if isinstance(v, str):
                if HAN.search(v): out.append((v, ctx))
            else:
                walk(v, out, k)
    elif isinstance(o, list):
        for v in o:
            if isinstance(v, str):
                if HAN.search(v): out.append((v, ''))
            else:
                walk(v, out, key)


def main():
    seen, dst = set(), ROOT / 'data/i18n/content_src'
    dst.mkdir(parents=True, exist_ok=True)
    allrows = []
    for a in AREAS:
        out = []
        for p in sorted(Path(x) for x in glob.glob(str(DATA / a / '**/*'), recursive=True)):
            if p.name == 'steps.json': continue   # 스텝 목록의 한국어는 도구 메모
            if p.suffix == '.json':
                walk(json.loads(p.read_text(encoding='utf-8')), out)
            elif p.suffix == '.csv':
                for r in csv.DictReader(p.open(encoding='utf-8')):
                    if HAN.search(r.get('ko') or ''): out.append((r['ko'], r.get('word', '')))
        rows = []
        for ko, pl in out:
            if ko in seen: continue
            seen.add(ko); rows.append({'ko': ko, 'pl': pl} if pl else {'ko': ko})
        (dst / f'{a}.json').write_text(json.dumps(rows, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        allrows += rows
        print(f'{a}: {len(rows)}문장 · {sum(len(r["ko"]) for r in rows):,}글자 · 폴란드어 짝 {sum("pl" in r for r in rows)}')
    cd = ROOT / 'data/i18n/content_chunks'
    cd.mkdir(parents=True, exist_ok=True)
    for f in cd.glob('c*.json'): f.unlink()
    n = 0
    for i in range(0, len(allrows), CHUNK):
        n += 1
        (cd / f'c{n}.json').write_text(json.dumps(allrows[i:i + CHUNK], ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print(f'모두 {len(allrows)}문장 · 묶음 {n}개')


if __name__ == '__main__':
    main()
