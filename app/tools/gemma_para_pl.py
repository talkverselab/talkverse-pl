#!/usr/bin/env python3
"""밑글(data/review/new/draft/*.md)을 한 편씩 GB10 젬마에 보내 줄마다 바꿔 말한 문장 2개를 받는다(12-03 소수언어 방식).
  python3 tools/gemma_para_pl.py [편id …]   → data/review/new/gemma/<편id>.json  {"턴": ["변형1", "변형2"], …}
한 요청에 2~3편(L1 3편·L2 2편), 제한 시간 30분, 실패하면 5분 뒤 한 번 더. 서버 설정은 건드리지 않는다(요청 본문은 공지 그대로)."""
import json, os, re, sys, time, urllib.request, glob
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
URL = 'http://100.84.94.23:11434/api/chat'
OUT = f'{R}/data/review/new/gemma'


def episodes():
    eps, cur = [], None
    for p in sorted(glob.glob(f'{R}/data/review/new/draft/*.md')):
        for l in open(p, encoding='utf-8'):
            l = l.strip()
            if l.startswith('==='):
                c = [x.strip() for x in l.lstrip('= ').split('|')]
                cur = {'id': c[0], 'title': c[1], 'scene': c[2], 'b': c[3], 'turns': []}
                eps.append(cur)
            elif cur and re.match(r'\d+ \|', l):
                c = [x.strip() for x in l.split('|')]
                cur['turns'].append({'n': c[0], 'sp': c[1], 'pl': c[2], 'pl_f': c[3], 'ko': c[4], 'key': c[5]})
    return eps


def ask(group):
    """편 2~3개를 한 요청에(사용자 12-03 pl 창 「2~3개씩 보내」) — 줄 번호는 「편:턴」."""
    parts = []
    for ep in group:
        lines = []
        for t in ep['turns']:
            keep = t['key'].split('=')[0].strip() if t['key'] != '-' else ''
            keep = '' if '...' in keep or '/' in keep else keep
            lines.append(f"{ep['id']}:{t['n']}. [{t['sp']}] {t['pl']}" + (f"   (ZACHOWAJ: {keep})" if keep and keep.lower().rstrip('?!.') in t['pl'].lower() else ''))
        parts.append(f"Dialog {ep['id']} — sytuacja: {ep['scene']} (B to {ep['b']})\n" + '\n'.join(lines))
    sys_ = ('Jesteś dwudziestoparoletnią osobą z Krakowa. Dostajesz krótkie dialogi mówione z aplikacji do nauki polskiego. '
            'Dla każdej kwestii napisz 2 inne wersje, które znaczą to samo i brzmią naturalnie w mowie potocznej młodych Polaków. '
            'Zasady: ta sama osoba mówi, ten sam sens i ton, podobna długość (nie dłużej niż oryginał o więcej niż 2 słowa), '
            'proste słowa, poprawna gramatyka. A to uczący się polskiego Alex (mężczyzna) — zachowaj rodzaj męski w jego kwestiach i w zwrotach do niego. '
            'Jeśli przy kwestii jest (ZACHOWAJ: …), ten zwrot musi zostać bez zmian w obu wersjach. '
            'Wersje muszą różnić się od oryginału i od siebie. Odpowiedz tylko JSON-em, klucze dokładnie jak numery kwestii: {"L1-04:1": ["wersja", "wersja"], "L1-04:2": [...], ...} — bez komentarzy.')
    body = {'model': 'gemma4:31b-it-qat', 'stream': False, 'think': False, 'options': {'temperature': 0.7, 'num_ctx': 4096},
            'messages': [{'role': 'system', 'content': sys_}, {'role': 'user', 'content': '\n\n'.join(parts)}]}
    req = urllib.request.Request(URL, json.dumps(body).encode(), {'Content-Type': 'application/json'})
    txt = json.load(urllib.request.urlopen(req, timeout=1800))['message']['content']
    try:
        d = json.loads(re.search(r'\{.*\}', txt, re.S).group(0))
    except Exception:   # 끝 쉼표·주석이 섞인 답 — 줄 단위로 건짐
        d = {k: re.findall(r'"((?:[^"\\]|\\.)*)"', v) for k, v in re.findall(r'"(L\d-\d\d:\d+)"\s*:\s*\[(.*?)\]', txt, re.S)}
        open(f"{OUT}/_raw_{group[0]['id']}.txt", 'w', encoding='utf-8').write(txt)
    res = {}
    for ep in group:
        assert all(f"{ep['id']}:{t['n']}" in d and len(d[f"{ep['id']}:{t['n']}"]) >= 2 for t in ep['turns']), '줄이 모자람 ' + ep['id']
        res[ep['id']] = {t['n']: [str(x).strip() for x in d[f"{ep['id']}:{t['n']}"][:2]] for t in ep['turns']}
    return res


os.makedirs(OUT, exist_ok=True)
want = set(sys.argv[1:])
todo = [ep for ep in episodes() if not ((want and ep['id'] not in want) or os.path.exists(f"{OUT}/{ep['id']}.json"))]
groups = []
while todo:
    k = 3 if len(todo[0]['turns']) <= 8 else 2
    groups.append(todo[:k]); todo = todo[k:]
for group in groups:
    if os.path.exists(f'{OUT}/STOP'): print('STOP 파일이 있어 멈춤'); break   # 젬마는 차례제 — uk 의 「젬마 시작」 뒤에만(STOP 을 지우고 실행)
    name = '+'.join(ep['id'] for ep in group)
    for attempt in (1, 2):
        try:
            t0 = time.time(); res = ask(group)
            for e, d in res.items(): json.dump(d, open(f'{OUT}/{e}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            print(name, 'OK', round(time.time() - t0), 's', flush=True); break
        except Exception as e:
            print(name, '실패', attempt, repr(e)[:120], flush=True)
            if attempt == 1: time.sleep(300)
