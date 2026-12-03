#!/usr/bin/env python3
"""뜻풀이 번역 원고 검사: python3 tools/i18n/check_content.py <코드> [<폴더>] — 묶음마다 빠진 키·한글·자리표를 센다."""
import json, re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[2]
code = sys.argv[1]; d = R / 'data/i18n/content_tr' / (sys.argv[2] if len(sys.argv) > 2 else code)
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]'); PH = re.compile(r'\{[a-z_0-9]*\}')
tot = [0, 0, 0, 0, 0]
for p in sorted((R / 'data/i18n/content_chunks').glob('c*.json'), key=lambda x: int(x.stem[1:])):
    keys = [x['ko'] for x in json.loads(p.read_text(encoding='utf-8'))]
    q = d / p.name
    t = json.loads(q.read_text(encoding='utf-8')) if q.exists() else {}
    miss = sum(k not in t for k in keys); empty = sum(t.get(k) == '' for k in keys)
    han = sum(bool(t.get(k)) and bool(HAN.search(t[k])) for k in keys)
    ph = sum(bool(t.get(k)) and sorted(PH.findall(k)) != sorted(PH.findall(t[k])) for k in keys)
    for i, v in enumerate((len(keys), miss, empty, han, ph)): tot[i] += v
    if miss or han or ph: print(p.stem, '빠짐', miss, '빈값', empty, '한글', han, '자리표', ph)
print(code, '문장 %d · 빠짐 %d · 빈값 %d · 한글 %d · 자리표 %d' % tuple(tot))
