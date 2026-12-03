#!/usr/bin/env python3
"""밑글(data/review/new/draft/*.md)을 한 편씩 GB10 젬마에 보내 줄마다 바꿔 말한 문장 2개를 받는다(12-03 소수언어 방식).
  python3 tools/gemma_para_pl.py [편id …]   → data/review/new/gemma/<편id>.json  {"턴": ["변형1", "변형2"], …}
한 번에 한 편, 제한 시간 30분, 실패하면 5분 뒤 한 번 더. 서버 설정은 건드리지 않는다(요청 본문은 공지 그대로)."""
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


def ask(ep):
    lines = []
    for t in ep['turns']:
        keep = t['key'].split('=')[0].strip() if t['key'] != '-' else ''
        keep = '' if '...' in keep or '/' in keep else keep
        lines.append(f"{t['n']}. [{t['sp']}] {t['pl']}" + (f"   (ZACHOWAJ: {keep})" if keep and keep.lower().rstrip('?!.') in t['pl'].lower() else ''))
    sys_ = ('Jesteś dwudziestoparoletnią osobą z Krakowa. Dostajesz krótki dialog mówiony z aplikacji do nauki polskiego. '
            'Dla każdej kwestii napisz 2 inne wersje, które znaczą to samo i brzmią naturalnie w mowie potocznej młodych Polaków. '
            'Zasady: ta sama osoba mówi, ten sam sens i ton, podobna długość (nie dłużej niż oryginał o więcej niż 2 słowa), '
            'proste słowa, poprawna gramatyka. A to uczący się polskiego Alex (mężczyzna) — zachowaj rodzaj męski w jego kwestiach i w zwrotach do niego. '
            f"B to {ep['b']}. Jeśli przy kwestii jest (ZACHOWAJ: …), ten zwrot musi zostać bez zmian w obu wersjach. "
            'Wersje muszą różnić się od oryginału i od siebie. Odpowiedz tylko JSON-em: {"1": ["wersja", "wersja"], "2": [...], ...} — bez komentarzy.')
    body = {'model': 'gemma4:31b-it-qat', 'stream': False, 'think': False, 'options': {'temperature': 0.7, 'num_ctx': 4096},
            'messages': [{'role': 'system', 'content': sys_}, {'role': 'user', 'content': f"Sytuacja: {ep['scene']}\n\n" + '\n'.join(lines)}]}
    req = urllib.request.Request(URL, json.dumps(body).encode(), {'Content-Type': 'application/json'})
    txt = json.load(urllib.request.urlopen(req, timeout=1800))['message']['content']
    try:
        d = json.loads(re.search(r'\{.*\}', txt, re.S).group(0))
    except Exception:   # 끝 쉼표·주석이 섞인 답 — 줄 단위로 건짐
        d = {k: re.findall(r'"((?:[^"\\\\]|\\\\.)*)"', v) for k, v in re.findall(r'"(\d+)"\s*:\s*\[(.*?)\]', txt, re.S)}
        open(f"{OUT}/_raw_{ep['id']}.txt", 'w', encoding='utf-8').write(txt)
    assert all(t['n'] in d and len(d[t['n']]) >= 2 for t in ep['turns']), '줄이 모자람'
    return {k: [str(x).strip() for x in v[:2]] for k, v in d.items() if k.isdigit()}


os.makedirs(OUT, exist_ok=True)
want = set(sys.argv[1:])
for ep in episodes():
    o = f"{OUT}/{ep['id']}.json"
    if (want and ep['id'] not in want) or os.path.exists(o): continue
    if os.path.exists(f'{OUT}/STOP'): print('STOP 파일이 있어 멈춤'); break   # 젬마는 차례제 — uk 의 「젬마 시작」 뒤에만(STOP 을 지우고 실행)
    for attempt in (1, 2):
        try:
            t0 = time.time(); d = ask(ep)
            json.dump(d, open(o, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            print(ep['id'], 'OK', round(time.time() - t0), 's', flush=True); break
        except Exception as e:
            print(ep['id'], '실패', attempt, repr(e)[:120], flush=True)
            if attempt == 1: time.sleep(300)
