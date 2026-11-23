"""폴란드어 회화 JSON ↔ Grok 재작성용 txt.
  python3 tools/grok/pl_grok_io.py export <id>...   → data/review/grok/src/<id>.txt
  python3 tools/grok/pl_grok_io.py check <id>       → out/<id>.md 를 읽어 줄 수·화자·형식 검사(파일은 안 바꿈)
  python3 tools/grok/pl_grok_io.py apply "<날짜 메모>" <id>...  → Grok 답 그대로 JSON 에 반영(독음만 다시)
"""
import json, glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); import records  # noqa: E402
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DLG = os.path.join(ROOT, 'assets/data/dialogues')
SRC = os.path.join(ROOT, 'data/review/grok/src'); OUT = os.path.join(ROOT, 'data/review/grok/out')
RULES = os.path.join(ROOT, 'docs/DIALOGUE_RULES_pl.md')

def path(i):
    p = glob.glob(f'{DLG}/R*/*/{i}.json')
    if not p: sys.exit(f'없음: {i}')
    return p[0]

def fixes():
    m = {}
    for l in open(RULES, encoding='utf8'):
        c = [x.strip() for x in l.split('|')]
        if len(c) >= 5 and re.match(r'r\d_', c[1]): m[c[1]] = c[3]
    return m

def export(i):
    d = json.load(open(path(i), encoding='utf8')); fx = fixes()
    L = [f'=== {i}', f"kind: {d['kind']}", f"title: {d['title']}", f"emoji: {d['emoji']}", f"scene: {d['scene']}",
         f"b: {d['speakers'].get('B')}", f"register: {d['register']}", f"twist: {d['twist_type']}",
         f"goal: {d['goal']}", f"expressions: {'; '.join(d['expressions'])}",
         'inflect: ' + ' / '.join(' → '.join(x) for x in d['inflect'])]
    if i in fx: L.append(f'fix: {fx[i]}')
    for t in d['turns']:
        row = [str(t['num']), t['speaker'], t['es'], t.get('es_f') or '-', t['ko'] or '', t.get('note') or '', 'emotion=' + (t.get('emotion') or 'neutral')]
        if t.get('twist'): row.append('TWIST')
        L.append(' | '.join(row))
    os.makedirs(SRC, exist_ok=True)
    open(f'{SRC}/{i}.txt', 'w', encoding='utf8').write('\n'.join(L) + '\n')

def parse(i):
    s = open(f'{OUT}/{i}.md', encoding='utf8').read()
    m = re.search(r'```[a-z]*\n(.*?)```', s, re.S); s = m.group(1) if m else s
    rows = [[c.strip() for c in l.split('|')] for l in s.splitlines() if re.match(r'\s*\d+\s*\|', l)]
    # 형식만 고침(11-23): Grok 이 여자판 칸 뒤에 빈 칸 「-」 하나를 더 넣은 줄(8칸·「- | -」)은 그 빈 칸을 뺀다 — 내용은 그대로
    return [r[:4] + r[5:] if len(r) >= 8 and r[3] == '-' and r[4] == '-' and r[7].startswith('emotion=') else r for r in rows]

def check(i):
    d = json.load(open(path(i), encoding='utf8')); rows = parse(i); err = []
    if len(rows) != len(d['turns']): err.append(f'줄 수 {len(rows)} ≠ {len(d["turns"])}')
    for t, r in zip(d['turns'], rows):
        if len(r) < 7: err.append(f'{t["num"]}: 칸 {len(r)}'); continue
        if r[1] != t['speaker']: err.append(f'{t["num"]}: 화자 {r[1]}≠{t["speaker"]}')
        if r[2] == t['es']: err.append(f'{t["num"]}: 그대로')
        if t.get('es_f') and r[3] in ('-',''): err.append(f'{t["num"]}: es_f 빠짐')
        if not r[6].startswith('emotion='): err.append(f'{t["num"]}: emotion 없음')
    print(i, 'OK' if not err else '; '.join(err)); return not err

def apply(i, when):
    """out/<id>.md 의 Grok 답을 그대로 JSON 에 넣는다(대사·여자판·뜻·메모·감정·반전·제목·장면·이모지). 독음만 rd_pl 로 다시."""
    sys.path.insert(0, os.path.join(ROOT, 'tools')); from rd_pl import to_rd
    p = path(i); d = json.load(open(p, encoding='utf8')); rows = parse(i)
    bad = len(rows) != len(d['turns']) or any(len(r) < 7 or r[1] != t['speaker'] or not r[6].startswith('emotion=') for t, r in zip(d['turns'], rows))
    if bad: print(i, '형식·화자 오류 — 건너뜀'); return  # 「그대로」 줄은 Grok 답이라 받아들인다
    s = open(f'{OUT}/{i}.md', encoding='utf8').read()
    for k in ('title', 'emoji', 'scene'):
        m = re.search(rf'^{k}: (.+)$', s, re.M)
        if m: d[k] = m.group(1).strip()
    for t, r in zip(d['turns'], rows):
        es, esf = r[2], ('' if r[3] in ('-', '') else r[3])
        if es != t['es'] or esf != t.get('es_f', ''):
            for k in ('segs', 'segs_f', 'rd_manual'): t.pop(k, None)
        t['es'] = es; t['rd'] = to_rd(es)
        if esf:
            t['es_f'] = esf; t['rd_f'] = to_rd(esf)
            if 'gender_m' not in t.setdefault('tags', []): t['tags'].append('gender_m')
        else:
            t.pop('es_f', None); t.pop('rd_f', None)
            if 'gender_m' in t.get('tags', []): t['tags'].remove('gender_m')
        t['ko'] = r[4]; t['note'] = '' if r[5] in ('-',) else r[5]
        t['emotion'] = r[6].split('=', 1)[1].strip()
        t['twist'] = any(x.strip().upper() == 'TWIST' for x in r[7:])
    d.pop('status', None); d.pop('review', None)  # 작업 기록은 앱 원고 밖(records.json, 11-23)
    records.set(i, status='grok', review_key='grok_rewrite', review_val=when)
    open(p, 'w', encoding='utf8').write(json.dumps(d, ensure_ascii=False, indent=1) + '\n'); print(i, '반영')

if __name__ == '__main__':
    cmd, ids = sys.argv[1], sys.argv[2:]
    if cmd == 'apply':
        when = ids[0]; [apply(i, when) for i in ids[1:]]
    else:
        for i in ids: export(i) if cmd == 'export' else check(i)
