#!/usr/bin/env python3
"""필수 회화 10편을 한 장짜리 보기 페이지로 만든다(검토용, 앱에는 안 들어감).
쓰기: python3 tools/tv_page.py  →  data/newdlg/TV/page/index.html
"""
import json, html, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
# tv_01·02 는 검수로 대사가 바뀌었지만 음성이 옛 대사라 앱·서버에는 옛 판 — 이 페이지는 검수 판을 보인다
OLD = {
    'tv_01': 'data/newdlg/TV/reviewed/tv_01.json',
    'tv_02': 'data/newdlg/TV/reviewed/tv_02.json',
    'tv_03': 'assets/data/dialogues/R1/life/tv_03.json',
    'tv_04': 'assets/data/dialogues/R1/survival/tv_04.json',
    'tv_05': 'assets/data/dialogues/R1/life/tv_05.json',
    'tv_06': 'assets/data/dialogues/R1/friends/tv_06.json',
    'tv_07': 'assets/data/dialogues/R1/life/tv_07.json',
    'tv_08': 'assets/data/dialogues/R1/life/tv_08.json',
    'tv_09': 'assets/data/dialogues/R1/friends/tv_09.json',
    'tv_10': 'assets/data/dialogues/R1/survival/tv_10.json',
}
FIRST = {'tv_01', 'tv_02', 'tv_03', 'tv_04', 'tv_05'}  # 12-19 에 먼저 나온 편
# 있던 5편은 원고에 why 가 없어 여기에 둔다.
WHY_OLD = {
    'tv_01': '전화번호·주소·방 번호처럼 숫자를 한 자리씩 듣고 말하는 일이 첫날부터 생긴다.',
    'tv_02': '폴란드어 시간은 「여덟 시 반」을 「아홉 시의 절반」(wpół do dziewiątej)이라고 해서 약속에 한 시간씩 어긋난다.',
    'tv_03': '요일은 「w + 대격」(w poniedziałek, w niedzielę)으로 모양이 바뀌고, 일요일에는 가게가 쉰다.',
    'tv_04': '즈워티·그로시는 수에 따라 złoty·złote·złotych 로 달라져 계산대에서 바로 걸린다.',
    'tv_05': 'sto·tysiąc·milion 과 tysiące·tysięcy 의 갈림은 집세·값 이야기에서 꼭 필요하다.',
}


def load():
    eps = []
    for i in range(1, 11):
        eid = 'tv_%02d' % i
        p = ROOT / OLD[eid]
        if not p.exists():
            continue
        j = json.loads(p.read_text())
        title = j.get('title', '')
        topic, _, sub = title.partition('·')
        eps.append({
            'id': eid, 'n': i, 'new': eid not in FIRST,
            'topic': topic.replace('필수 회화', '').strip(), 'sub': sub.strip(),
            'scene': j.get('scene', ''), 'goal': j.get('goal', ''),
            'why': j.get('why') or WHY_OLD.get(eid, ''),
            'by': j.get('by', ''),
            'speakers': j.get('speakers', {}),
            'turns': [{k: t.get(k, '') for k in ('num', 'speaker', 'es', 'rd', 'ko', 'note')}
                      | {'twist': bool(t.get('twist'))} for t in j['turns']],
        })
    return eps


PAGE = r'''<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>폴란드어 필수 회화</title>
<meta name="claude:search" content="폴란드어 필수 회화 원고를 한 화면에 한 편씩 넘겨 보는 검토용 페이지입니다. 편마다 주제와 고른 까닭이 머리에 있고, 아래에 화자·폴란드어 원문·한글 발음·한국어 뜻이 채팅 말풍선으로 이어집니다. 위쪽 번호나 좌우 화살표로 편을 옮깁니다.">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Bitter:wght@500;700&family=Noto+Sans+KR:wght@400;500;700&display=swap" rel="stylesheet">
<style>
/* 배치: 위에 편 번호 줄, 아래는 옆으로 넘기는 편 화면(한 화면 한 편, 안에서 세로로 읽음) */
:root{
  --paper:#f3f5f8; --card:#ffffff; --ink:#18233a; --soft:#5d6880; --line:#d9dee8;
  --red:#c44536; --red-wash:#fbe9e6; --me:#1f3b6e; --me-ink:#ffffff;
  --display:"Bitter","Noto Sans KR",Georgia,serif; --body:"Noto Sans KR",system-ui,-apple-system,sans-serif;
}
@media (prefers-color-scheme: dark){
  :root:not([data-theme="light"]){
    --paper:#10151f; --card:#1a2130; --ink:#e9edf5; --soft:#9aa5ba; --line:#2c3547;
    --red:#ee7b6c; --red-wash:#3a2020; --me:#34578f; --me-ink:#ffffff; color-scheme:dark;
  }
}
:root[data-theme="dark"]{
  --paper:#10151f; --card:#1a2130; --ink:#e9edf5; --soft:#9aa5ba; --line:#2c3547;
  --red:#ee7b6c; --red-wash:#3a2020; --me:#34578f; --me-ink:#ffffff; color-scheme:dark;
}
*{box-sizing:border-box}
html,body{height:100%;margin:0}
body{background:var(--paper);color:var(--ink);font-family:var(--body);font-size:16px;line-height:1.55;display:flex;flex-direction:column}
header{flex:none;padding:12px 16px 10px;border-bottom:1px solid var(--line);background:var(--card);display:flex;flex-wrap:wrap;gap:10px 18px;align-items:center}
h1{font-family:var(--display);font-size:20px;margin:0;font-weight:700;letter-spacing:-.01em}
h1 small{font-family:var(--body);font-weight:400;font-size:13px;color:var(--soft);margin-left:8px}
nav{display:flex;gap:6px;flex-wrap:wrap;align-items:center}
nav a{min-width:34px;height:34px;padding:0 8px;display:inline-flex;align-items:center;justify-content:center;border:1px solid var(--line);border-radius:17px;color:var(--ink);text-decoration:none;font-variant-numeric:tabular-nums;font-size:14px;background:var(--card)}
nav a.new{border-color:var(--red);color:var(--red)}
nav a[aria-current="true"]{background:var(--ink);color:var(--card);border-color:var(--ink)}
nav a.new[aria-current="true"]{background:var(--red);border-color:var(--red);color:#fff}
nav a:focus-visible,button:focus-visible{outline:2px solid var(--red);outline-offset:2px}
.step{margin-left:auto;display:flex;gap:6px}
button{font:inherit;height:34px;padding:0 14px;border:1px solid var(--line);border-radius:17px;background:var(--card);color:var(--ink);cursor:pointer}
main{flex:1;min-height:0;display:flex;overflow-x:auto;scroll-snap-type:x mandatory;scrollbar-width:none}
main::-webkit-scrollbar{display:none}
section{flex:0 0 100%;min-width:0;scroll-snap-align:start;overflow-y:auto;padding:22px 16px 56px}
.wrap{max-width:680px;margin:0 auto;display:flex;flex-direction:column;gap:18px}
.head{display:flex;flex-direction:column;gap:8px}
.kicker{display:flex;gap:8px;align-items:center;font-size:13px;color:var(--soft);font-variant-numeric:tabular-nums}
.pill{font-size:12px;padding:1px 9px;border-radius:10px;border:1px solid var(--line);color:var(--soft)}
.pill.new{border-color:var(--red);color:var(--red)}
h2{font-family:var(--display);font-size:28px;line-height:1.2;margin:0;text-wrap:balance;letter-spacing:-.01em}
h2 span{display:block;font-family:var(--body);font-size:16px;font-weight:500;color:var(--soft);margin-top:4px}
.why{background:var(--red-wash);border-left:3px solid var(--red);padding:10px 14px;border-radius:0 8px 8px 0}
.why b{display:block;font-size:12px;color:var(--red);letter-spacing:.04em}
.scene{color:var(--soft);font-size:14px;margin:0}
.chat{display:flex;flex-direction:column;gap:12px}
.turn{display:flex;flex-direction:column;gap:3px;max-width:86%;align-items:flex-start}
.turn.me{align-self:flex-end;align-items:flex-end}
.who{font-size:12px;color:var(--soft)}
.bubble{background:var(--card);border:1px solid var(--line);border-radius:4px 16px 16px 16px;padding:10px 14px}
.me .bubble{background:var(--me);border-color:var(--me);color:var(--me-ink);border-radius:16px 4px 16px 16px}
.pl{font-family:var(--display);font-size:18px;font-weight:500;line-height:1.35;overflow-wrap:anywhere}
.rd{font-size:12.5px;opacity:.66;margin-top:2px}
.ko{font-size:14.5px;margin-top:6px;padding-top:6px;border-top:1px solid color-mix(in srgb,currentColor 18%,transparent)}
.note{font-size:12.5px;color:var(--soft);max-width:100%}
.twist .bubble{box-shadow:0 0 0 2px var(--red)}
.foot{font-size:12px;color:var(--soft);border-top:1px solid var(--line);padding-top:10px}
@media (max-width:480px){h2{font-size:23px}.turn{max-width:94%}.step{margin-left:0}}
@media (prefers-reduced-motion:no-preference){main{scroll-behavior:smooth}}
</style>
</head>
<body>
<header>
  <h1>폴란드어 필수 회화<small>__COUNT__편 · 빨간 번호가 새로 쓴 편</small></h1>
  <nav id="nav" aria-label="편 고르기"></nav>
  <div class="step"><button id="prev" type="button">← 앞 편</button><button id="next" type="button">다음 편 →</button></div>
</header>
<main id="main"></main>
<script id="data" type="application/json">__DATA__</script>
<script>
const eps = JSON.parse(document.getElementById('data').textContent);
const main = document.getElementById('main'), nav = document.getElementById('nav');
const el = (tag, cls, text) => { const e = document.createElement(tag); if (cls) e.className = cls; if (text != null) e.textContent = text; return e; };
for (const ep of eps) {
  const a = el('a', ep.new ? 'new' : '', String(ep.n)); a.href = '#' + ep.id.replace('_', '-'); a.title = ep.topic; nav.append(a);
  const sec = el('section'); sec.id = ep.id.replace('_', '-');
  const wrap = el('div', 'wrap'), head = el('div', 'head');
  const kick = el('div', 'kicker'); kick.append(el('span', '', ep.n + ' / ' + eps.length), el('span', 'pill' + (ep.new ? ' new' : ''), ep.new ? '새로 쓴 편' : '있던 편'), el('span', '', ep.turns.length + '줄'));
  const h2 = el('h2', '', ep.topic); if (ep.sub) h2.append(el('span', '', ep.sub));
  head.append(kick, h2);
  if (ep.why) { const w = el('div', 'why'); w.append(el('b', '', '이 주제를 고른 까닭'), document.createTextNode(ep.why)); head.append(w); }
  if (ep.scene) head.append(el('p', 'scene', '장면 · ' + ep.scene));
  const chat = el('div', 'chat');
  for (const t of ep.turns) {
    const me = t.speaker === 'A';
    const row = el('div', 'turn' + (me ? ' me' : '') + (t.twist ? ' twist' : ''));
    const name = me ? '나' : (ep.speakers[t.speaker] || t.speaker);
    row.append(el('div', 'who', name + (t.twist ? ' · 반전' : '')));
    const b = el('div', 'bubble'); b.append(el('div', 'pl', t.es));
    if (t.rd) b.append(el('div', 'rd', t.rd));
    b.append(el('div', 'ko', t.ko)); row.append(b);
    if (t.note) row.append(el('div', 'note', t.note));
    chat.append(row);
  }
  wrap.append(head, chat);
  if (ep.goal) wrap.append(el('div', 'foot', '익히는 것 · ' + ep.goal));
  sec.append(wrap); main.append(sec);
}
const secs = [...main.children], links = [...nav.children];
let cur = 0;
const mark = i => { cur = i; links.forEach((a, k) => a.setAttribute('aria-current', k === i ? 'true' : 'false')); };
const go = i => { i = Math.max(0, Math.min(secs.length - 1, i)); main.scrollTo({ left: secs[i].offsetLeft }); mark(i); };
const fromHash = () => { const i = secs.findIndex(s => '#' + s.id === location.hash); go(i < 0 ? 0 : i); };
links.forEach((a, i) => a.addEventListener('click', e => { e.preventDefault(); go(i); history.replaceState(null, '', '#' + secs[i].id); }));
document.getElementById('prev').addEventListener('click', () => go(cur - 1));
document.getElementById('next').addEventListener('click', () => go(cur + 1));
addEventListener('keydown', e => { if (e.key === 'ArrowLeft') go(cur - 1); if (e.key === 'ArrowRight') go(cur + 1); });
let tick; main.addEventListener('scroll', () => { clearTimeout(tick); tick = setTimeout(() => mark(Math.round(main.scrollLeft / main.clientWidth)), 80); });
addEventListener('hashchange', fromHash); fromHash();
</script>
</body>
</html>
'''

if __name__ == '__main__':
    eps = load()
    out = ROOT / 'data/newdlg/TV/page/index.html'
    out.parent.mkdir(parents=True, exist_ok=True)
    data = json.dumps(eps, ensure_ascii=False).replace('</', '<\\/')
    out.write_text(PAGE.replace('__DATA__', data).replace('__COUNT__', str(len(eps))))
    print(len(eps), '편 →', out)
