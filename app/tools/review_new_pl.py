#!/usr/bin/env python3
"""새 회화(Gemini 작성) 리뷰 페이지를 만든다 → data/review/new/page/index.html (아티팩트로 올림).
  python3 tools/review_new_pl.py
Gemini 답 data/review/new/out/*.md 를 읽고, 편마다 턴 수·구간 낱말을 잰다(구간은 tools/progress_pl.py 와 같은 임시 5,000 기준).
Claude 검토는 data/review/new/claude_review.json: {편id: {"title": 한국어 제목, "scene": 한국어 장면, "notes": [검토 줄], "fix": {"턴": {"pl":…,"pl_f":…,"ko":…,"note":…}}}}.
사용자 메모는 아티팩트 db 의 memos/<편id> 에 저장된다(읽기: db_list)."""
import csv, glob, html, json, os, pickle, re
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
E = html.escape
NAME = {'m': ('Alex', '알렉스'), 'f': ('Stella', '스텔라')}   # 학습자 A 의 이름(사용자 12-02 「이름 그냥 정해서 진행해」 — 사용자 지정 「John으로 해」, 폴란드어에서 격 변화 없이 씀)
ENDS = {'L1': (116, 660, 8), 'L2': (660, 1098, 12)}
rank = {r['word']: i + 1 for i, r in enumerate(csv.DictReader(open(f'{R}/../data/cliff/pl_lemma_levels_20261201.csv', encoding='utf-8')))}
pk = f'{R}/../.local_tools/f2l.pkl'
f2l = pickle.load(open(pk, 'rb')) if os.path.exists(pk) else {}
rev = json.load(open(f'{R}/data/review/new/claude_review.json', encoding='utf-8')) if os.path.exists(f'{R}/data/review/new/claude_review.json') else {}
EMO = {'neutral': '담담', 'polite': '공손', 'cheerful': '밝음', 'amused': '유쾌', 'teasing': '놀림', 'excited': '신남', 'surprised': '놀람', 'annoyed': '짜증', 'sad': '슬픔', 'worried': '걱정', 'flustered': '당황', 'shy': '수줍음', 'gentle': '다정'}

eps = []
for p in sorted(glob.glob(f'{R}/data/review/new/out/*.md')):
    cur = None
    for l in open(p, encoding='utf-8'):
        l = l.strip()
        if l.startswith('==='):
            c = [x.strip() for x in l.lstrip('= ').split('|')]
            c = [re.sub(r'(?<![가-힣])존(?![재경중엄댓])', '{name}', x.replace('John', '{name}').replace('Alex', '{name}')) for x in c]
            cur = {'id': c[0], 'title': c[1] if len(c) > 1 else '', 'scene': c[2] if len(c) > 2 else '', 'b': c[3] if len(c) > 3 else '', 'turns': []}
            eps.append(cur)
        elif cur and l.startswith('받아쓰기'):
            cur['dict'] = re.findall(r'\d+', l)
        elif cur and re.match(r'\d+\s*\|', l):
            c = [x.strip() for x in l.split('|')]
            if len(c) >= 7 and c[2] == '-':      # Gemini 가 B 줄 앞에 빈 칸을 하나 더 넣은 묶음(L2_b6) — 형식만 바로잡음
                c = c[:2] + c[3:]
                if len(c) == 6: c = c[:3] + ['-'] + c[3:]
            if len(c) >= 7:   # Gemini 가 이름을 그대로 쓴 자리를 이름 자리 표시로(남·여 판에서 John/Stella 로 바뀜)
                c[2], c[3] = c[2].replace('John', '{name}').replace('Alex', '{name}'), c[3].replace('John', '{name}').replace('Alex', '{name}')
                c[4] = c[4].replace('John', '{name}')
                c[4] = re.sub(r'(?<![가-힣])존(?![재경중엄댓])', '{name}', c[4])
            if len(c) >= 7 and c[3] == c[2]: c[3] = '-'   # 여성판이 남성판과 같으면 없는 것으로
            if len(c) >= 7:
                cur['turns'].append({'n': c[0], 'sp': c[1], 'pl': c[2], 'pl_f': '' if c[3] in ('-', '') else c[3], 'ko': c[4], 'note': '' if c[5] == '-' else c[5], 'emo': c[6].replace('emotion=', '') if c[6].replace('emotion=', '') in EMO else 'neutral'})


def measure(ep):
    lv = ep['id'][:2]; lo, hi, want = ENDS[lv]
    ws = [w for t in ep['turns'] for w in re.findall(r'[a-ząćęłńóśźż]+', re.sub(r'\{[a-z]+\}', ' ', t['pl']).lower())]
    rk = [(w, rank.get(f2l.get(w, w), 10 ** 9)) for w in ws]
    out = sorted({w for w, r in rk if r > hi}); new = {f2l.get(w, w) for w, r in rk if lo < r <= hi}
    return {'turns': len(ep['turns']), 'want': want, 'known': round(sum(r <= hi for _, r in rk) * 100 / max(1, len(rk))), 'new': len(new), 'out': out}


cards = []
for ep in eps:
    m = measure(ep); r = rev.get(ep['id'], {}); fix = r.get('fix', {})
    rows = []
    def nm(x, g, k=1):
        n = NAME[g][k]
        if k == 0: return x.replace('{name}', n)
        jong = (ord(n[-1]) - 0xAC00) % 28 != 0      # 받침이 있으면 과·이·은·을, 없으면 와·가·는·를
        gwa, i, eun, eul = ('과', '이', '은', '을') if jong else ('와', '가', '는', '를')
        return (x.replace('{name}과(와)', n + gwa).replace('{name}와(과)', n + gwa).replace('{name}와', n + gwa).replace('{name}과', n + gwa)
                .replace('{name}가', n + i).replace('{name}이 ', n + i + ' ').replace('{name}는', n + eun).replace('{name}은', n + eun)
                .replace('{name}를', n + eul).replace('{name}을', n + eul).replace('{name}이야', n + ('이야' if jong else '야')).replace('{name}', n))
    for t in ep['turns']:
        fx = fix.get(t['n'], {})
        om, of = t['pl'], (t['pl_f'] or t['pl'])                       # Gemini 원문(남·여)
        nm_ = fx.get('pl', om)                                          # 고친 남성판
        nf_ = (fx['pl_f'] or nm_) if 'pl_f' in fx else (t['pl_f'] or nm_)   # 고친 여성판('' = 남성판과 같음)
        def line(k, cls, g, lang=''):
            if k == 'pl': old, new = (om, nm_) if g == 'm' else (of, nf_)
            else: old, new = t[k], fx.get(k, t[k])
            kk = 0 if k in ('pl', 'note') else 1
            if new == old: return f'<div class="{cls}"{lang}>{E(nm(old, g, kk))}</div>' if old else ''
            return f'<div class="{cls} old"{lang}>{E(nm(old, g, kk))}</div><div class="{cls} fixd"{lang}>{E(nm(new, g, kk))}</div>'
        diff = nf_ != nm_
        body = ''.join(f'<div class="v{g}">{line("pl", "pl", g, " lang=\"pl\"")}{line("ko", "ko", g)}</div>' for g in 'mf')
        tag = '<span class="tag vf">남성판과 다른 줄</span>' if diff else ''
        if t['n'] in ep.get('dict', []): tag += '<span class="tag">받아쓰기</span>'
        rows.append(f'<li class="{"a" if t["sp"] == "A" else "b"}"><span class="sp">{E(t["sp"])}</span><div class="tx">{body}<div class="meta">{tag}{line("note", "nt", "m")}<span class="emo">{EMO.get(t["emo"], E(t["emo"]))}</span></div></div></li>')
    warn = []
    if m['turns'] != m['want']: warn.append(f'턴 수 {m["turns"]} (목표 {m["want"]})')
    notes = ''.join(f'<li>{E(n)}</li>' for n in r.get('notes', []))
    cl = f'<div class="claude"><b>Claude 검토</b><ul>{notes}</ul></div>' if notes else ('<div class="claude none">Claude 검토 전</div>' if ep['id'] not in rev else '<div class="claude ok">Claude 검토: 고칠 것 없음</div>')
    out = f'<details class="out"><summary>구간 밖 낱말 {len(m["out"])}개</summary><p lang="pl">{E(" · ".join(m["out"]))}</p></details>' if m['out'] else ''
    title = r.get('title') or ep['title']; scene = r.get('scene') or ep['scene']
    title = ''.join(f'<span class="v{g}">{E(nm(title, g))}</span>' for g in 'mf'); scene = ''.join(f'<span class="v{g}">{E(nm(scene, g))}</span>' for g in 'mf')
    def _d(t):
        fx = fix.get(t['n'], {}); m_ = fx.get('pl', t['pl']); f_ = (fx['pl_f'] or m_) if 'pl_f' in fx else (t['pl_f'] or m_)
        return f_ != m_
    ndiff = sum(1 for t in ep['turns'] if _d(t))
    chips = f'<span class="chip">{m["turns"]}턴</span><span class="chip">아는 낱말 {m["known"]}%</span><span class="chip">{ep["id"][:2]} 낱말 {m["new"]}개</span><span class="chip">여성판에서 달라지는 줄 {ndiff}</span>' + ''.join(f'<span class="chip warn">{E(w)}</span>' for w in warn)
    cards.append(f'''<article class="ep" id="{E(ep["id"])}" data-id="{E(ep["id"])}" data-lv="{ep["id"][:2]}">
<header><span class="lv {ep["id"][:2]}">{ep["id"][:2]}</span><h2>{title}</h2><span class="eid">{E(ep["id"])} · B = {E(ep["b"])}</span></header>
<p class="scene">{scene}</p><div class="chips">{chips}</div>
<ol class="turns">{"".join(rows)}</ol>{out}{cl}
<div class="memo"><div class="verdict" role="group" aria-label="판정"><button type="button" data-v="ok">통과</button><button type="button" data-v="fix">고칠 것 있음</button><button type="button" data-v="drop">버림</button></div>
<textarea id="memo-{E(ep["id"])}" rows="2" placeholder="메모 — 비워 두면 이상 없음"></textarea><span class="st" aria-live="polite"></span></div></article>''')

n1 = sum(e['id'].startswith('L1') for e in eps); n2 = len(eps) - n1
page = f'''<!DOCTYPE html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>폴란드어 새 회화 리뷰</title>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Sans:wght@400;600;700&family=Noto+Sans+KR:wght@400;500;700;900&display=swap">
<style>
/* 배치: 위에 진행 줄과 거르기, 아래로 편 카드(대사 → 검토 → 판정·메모) */
:root{{--bg:#f6f8f7;--card:#fff;--fg:#17211e;--mut:#5d6b66;--line:#dbe3df;--l1:#b58a00;--l2:#1f8a6b;--a:#eef3f1;--warn:#c2410c;--fix:#1f6f4a;--old:#9a3b3b;--acc:#2f6fb5;
--kr:"Noto Sans KR",system-ui,sans-serif;--pl:"Noto Sans","Noto Sans KR",system-ui,sans-serif}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--bg:#121816;--card:#1b2320;--fg:#e9efec;--mut:#9aa9a3;--line:#2c3733;--l1:#d9b23a;--l2:#4fc3a0;--a:#222c28;--warn:#fb923c;--fix:#6ad3a0;--old:#e08a8a;--acc:#6aa5e6;color-scheme:dark}}}}
:root[data-theme="dark"]{{--bg:#121816;--card:#1b2320;--fg:#e9efec;--mut:#9aa9a3;--line:#2c3733;--l1:#d9b23a;--l2:#4fc3a0;--a:#222c28;--warn:#fb923c;--fix:#6ad3a0;--old:#e08a8a;--acc:#6aa5e6;color-scheme:dark}}
*{{box-sizing:border-box}}
body{{margin:0;background:var(--bg);color:var(--fg);font-family:var(--kr);font-size:15px;line-height:1.6;padding:24px 16px 64px}}
main{{max-width:760px;margin:0 auto;display:flex;flex-direction:column;gap:18px}}
h1{{font-size:24px;font-weight:900;margin:0}} .mut{{color:var(--mut);margin:6px 0 0}}
.bar{{position:sticky;top:0;z-index:5;background:var(--bg);padding:10px 0;display:flex;flex-wrap:wrap;gap:8px;align-items:center;border-bottom:1px solid var(--line)}}
.bar button,.verdict button{{font:inherit;font-size:13px;padding:6px 12px;border-radius:999px;border:1px solid var(--line);background:var(--card);color:var(--fg);cursor:pointer}}
.bar button[aria-pressed="true"]{{background:var(--fg);color:var(--bg);border-color:var(--fg)}}
button:focus-visible,textarea:focus-visible,summary:focus-visible{{outline:2px solid var(--acc);outline-offset:2px}}
#count{{margin-left:auto;font-size:13px;color:var(--mut);font-variant-numeric:tabular-nums}}
.ep{{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:16px;display:flex;flex-direction:column;gap:10px}}
.ep header{{display:flex;flex-wrap:wrap;align-items:baseline;gap:6px 10px}}
.ep h2{{font-size:17px;font-weight:700;margin:0;min-width:0}}
.lv{{font-size:12px;font-weight:700;color:#fff;padding:1px 8px;border-radius:4px}} .lv.L1{{background:var(--l1)}} .lv.L2{{background:var(--l2)}}
.eid{{font-size:12px;color:var(--mut)}} .scene{{margin:0;color:var(--mut);font-size:14px}}
.chips{{display:flex;flex-wrap:wrap;gap:6px}} .chip{{font-size:12px;border:1px solid var(--line);border-radius:4px;padding:1px 7px;color:var(--mut)}} .chip.warn{{color:var(--warn);border-color:var(--warn)}}
.turns{{list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:8px}}
.turns li{{display:flex;gap:10px;padding:8px 10px;border-radius:8px}} .turns li.a{{background:var(--a)}}
.sp{{font-weight:700;font-size:13px;color:var(--mut);width:14px;flex:none}} .tx{{min-width:0;flex:1}}
.pl,.plf{{font-family:var(--pl);font-weight:600;font-size:16px;overflow-wrap:anywhere}} .plf{{font-weight:400}}
.tag{{font-size:11px;color:var(--mut);border:1px solid var(--line);border-radius:3px;padding:0 4px;margin-right:6px}}
.ko{{font-size:14px}} .meta{{display:flex;flex-wrap:wrap;gap:4px 10px;font-size:12px;color:var(--mut)}}
.vf{{display:none}} body[data-g="f"] .vf{{display:revert}} body[data-g="f"] .vm{{display:none}}
.gsel{{display:inline-flex;border:1px solid var(--line);border-radius:999px;overflow:hidden}} .gsel button{{border:0;border-radius:0}}
.old{{color:var(--old);text-decoration:line-through;text-decoration-thickness:1px;font-weight:400}} .fixd{{color:var(--fix)}}
.out summary{{cursor:pointer;font-size:13px;color:var(--mut)}} .out p{{margin:6px 0 0;font-family:var(--pl);font-size:14px}}
.claude{{border-left:3px solid var(--acc);padding:6px 12px;font-size:14px}} .claude ul{{margin:4px 0 0;padding-left:1.1em}} .claude.none,.claude.ok{{color:var(--mut);font-size:13px}}
.memo{{display:flex;flex-direction:column;gap:8px;border-top:1px solid var(--line);padding-top:10px}}
.verdict{{display:flex;flex-wrap:wrap;gap:6px}} .verdict button[aria-pressed="true"]{{background:var(--acc);border-color:var(--acc);color:#fff}}
textarea{{font:inherit;width:100%;border:1px solid var(--line);border-radius:8px;padding:8px 10px;background:var(--bg);color:var(--fg);resize:vertical}}
.st{{font-size:12px;color:var(--mut);min-height:1em}}
#warnbox{{border:1px solid var(--warn);color:var(--warn);border-radius:8px;padding:8px 12px;font-size:14px}}
</style></head><body><main>
<header><h1>폴란드어 새 회화 리뷰</h1>
<p class="mut">Gemini가 쓴 새 회화 {len(eps)}편입니다(L1 {n1}편 · 8턴, L2 {n2}편 · 12턴). 12-02 의견(쉽게, 유치하지 않게, 반전보다 심쿵 포인트, 살짝 야릇하게)을 반영해 전부 다시 쓴 판입니다. 위에서 남성 화자판(Alex)과 여성 화자판(Stella)을 바꿔 볼 수 있습니다. 내용은 같고, 화자 성별에 따라 달라지는 줄만 바뀝니다. 편마다 판정을 누르거나 메모를 적어 주세요. 메모가 없으면 이상 없음으로 봅니다. 지워진 줄은 Gemini 원문, 초록 줄은 Claude가 고친 것입니다. <a href="https://claude.ai/artifact/TPSwuq9V218anwWjPReJsv" style="color:var(--acc)">폴란드어 절벽구간과 진행률 페이지</a></p></header>
<div id="warnbox" hidden></div>
<div class="bar" role="group" aria-label="거르기"><span class="gsel" role="group" aria-label="학습자 성별"><button type="button" data-g="m" aria-pressed="true">남성 화자 · Alex</button><button type="button" data-g="f" aria-pressed="false">여성 화자 · Stella</button></span><button type="button" data-f="all" aria-pressed="true">전체</button><button type="button" data-f="todo" aria-pressed="false">아직 안 본 편</button><button type="button" data-f="L1" aria-pressed="false">L1</button><button type="button" data-f="L2" aria-pressed="false">L2</button><span id="count"></span></div>
{"".join(cards)}
</main>
<script>
const LS='pl_new_review_v1';let db=null;const state={{}};
const eps=[...document.querySelectorAll('.ep')];
function local(){{try{{return JSON.parse(localStorage.getItem(LS)||'{{}}')}}catch(e){{return {{}}}}}}
function paint(el){{const s=state[el.dataset.id]||{{}};el.querySelectorAll('.verdict button').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.v===s.verdict)));const t=el.querySelector('textarea');if(document.activeElement!==t)t.value=s.memo||'';}}
function count(){{const done=eps.filter(e=>{{const s=state[e.dataset.id];return s&&(s.verdict||s.memo)}}).length;document.getElementById('count').textContent='본 편 '+done+' / '+eps.length;}}
let filter='all';
function applyFilter(){{eps.forEach(e=>{{const s=state[e.dataset.id]||{{}};const seen=!!(s.verdict||s.memo);e.hidden=filter==='todo'?seen:(filter==='L1'||filter==='L2')?e.dataset.lv!==filter:false;}});}}
async function save(el){{const id=el.dataset.id,s=state[id]||{{}},st=el.querySelector('.st');s.at=new Date().toISOString();state[id]=s;
 try{{const d=local();d[id]=s;localStorage.setItem(LS,JSON.stringify(d))}}catch(e){{}}
 count();
 if(!db){{st.textContent='이 기기에만 저장됨(서버 연결 없음)';return}}
 st.textContent='저장 중…';
 try{{await db.doc('memos/'+id).set({{verdict:s.verdict||'',memo:s.memo||'',at:s.at}});st.textContent='저장됨'}}catch(e){{st.textContent='서버 저장 실패 — 이 기기에는 남아 있습니다'}}}}
eps.forEach(el=>{{
 el.querySelectorAll('.verdict button').forEach(b=>b.addEventListener('click',()=>{{const id=el.dataset.id;const s=state[id]||(state[id]={{}});s.verdict=s.verdict===b.dataset.v?'':b.dataset.v;paint(el);save(el);}}));
 const t=el.querySelector('textarea');let timer;t.addEventListener('input',()=>{{const s=state[el.dataset.id]||(state[el.dataset.id]={{}});s.memo=t.value;clearTimeout(timer);timer=setTimeout(()=>save(el),900);}});
 t.addEventListener('blur',()=>{{clearTimeout(timer);if((state[el.dataset.id]||{{}}).memo!==undefined)save(el);}});
}});
document.querySelectorAll('.bar button[data-f]').forEach(b=>b.addEventListener('click',()=>{{filter=b.dataset.f;document.querySelectorAll('.bar button[data-f]').forEach(x=>x.setAttribute('aria-pressed',String(x===b)));applyFilter();}}));
function setG(g){{document.body.dataset.g=g;document.querySelectorAll('.gsel button').forEach(x=>x.setAttribute('aria-pressed',String(x.dataset.g===g)));try{{localStorage.setItem(LS+'_g',g)}}catch(e){{}}}}
document.querySelectorAll('.gsel button').forEach(b=>b.addEventListener('click',()=>setG(b.dataset.g)));
try{{setG(localStorage.getItem(LS+'_g')||'m')}}catch(e){{setG('m')}}
Object.assign(state,local());eps.forEach(paint);count();
(async()=>{{
 const wb=document.getElementById('warnbox');
 try{{db=window.claude&&window.claude.use?await window.claude.use('db'):null}}catch(e){{db=null}}
 if(!db){{wb.hidden=false;wb.textContent='메모가 이 기기에만 저장됩니다. Claude가 읽으려면 claude.ai에 로그인한 상태로 이 페이지를 열어 주세요.';return}}
 const timer=setTimeout(()=>{{wb.hidden=false;wb.textContent='저장된 메모를 불러오지 못했습니다. 새로 적는 메모는 저장을 시도합니다.'}},10000);
 try{{db.collection('memos').onSnapshot(snap=>{{clearTimeout(timer);const docs=snap.docs||snap;(docs.forEach?docs:[]).forEach(d=>{{const v=d.data?(typeof d.data==='function'?d.data():d.data):d;const id=d.id;if(id&&v)state[id]={{verdict:v.verdict||'',memo:v.memo||'',at:v.at}};}});eps.forEach(paint);count();applyFilter();}},()=>{{clearTimeout(timer);wb.hidden=false;wb.textContent='저장된 메모를 불러오지 못했습니다.'}})}}catch(e){{clearTimeout(timer)}}
}})();
</script></body></html>'''
open(f'{R}/data/review/new/page/index.html', 'w', encoding='utf-8').write(page)
print('편', len(eps), 'L1', n1, 'L2', n2, '턴 수 어긋남', [e['id'] for e in eps if len(e['turns']) != ENDS[e['id'][:2]][2]], 'size', len(page), 'f2l', len(f2l))
