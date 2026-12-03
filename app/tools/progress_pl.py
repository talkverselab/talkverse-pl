#!/usr/bin/env python3
"""「폴란드어 절벽구간과 진행률」 페이지를 만든다(아티팩트 https://claude.ai/artifact/TPSwuq9V218anwWjPReJsv , slug d5aff556-264d-4320-8184-52859bbdc2f5 — jhaha 계정. 옛 주소 ETvjyoR25kLFPKJxbF2T1b 는 lab 계정 것이라 이 계정에서 못 고침) — 베트남어 페이지(~/talkverse/_shared/cliff_progress_sample_vi.html)와 같은 구성.
  python3 tools/progress_pl.py            → ../data/cliff/artifact/index.html
차례: ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표 ③ 구간 표·끊는 법·구간별 특징(+ 고를 안) ④ 그래프 3개(3,000 낱말까지) ⑤ 낱말 목록.
소수언어라 L3 까지. 구간은 사용자 확정 전 — POP(모집단) 을 바꿔 다시 돌리면 된다. 끊는 법은 vi 도구(cliff_levels.py)를 그대로 부른다.
자료: ../data/cliff/pl_lemma_levels_20261201.csv(기본형 빈도) · ../data/cliff/form_lemma_pl.json(회화·L0 문장 어형 → 기본형).
"""
import csv, glob, html, json, os, re, sys, datetime
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.expanduser('~/talkverse/vi/tools/freq')); sys.path.insert(0, f'{R}/tools')
import cliff_levels as CL
from rd_pl import to_rd

POP = 5000            # 100% 로 놓는 기본형 수(확정 전 — 고를 안: 2,000 · 3,000 · 5,000)
SHOW_X = 3000         # 그래프 가로축 끝
DROP = {w: '12세 기준(폭력·술·성)로 제외' for w in 'kurwa pieprzyć gówno seks dupa pierdolić dupek narkotyk dziwka jebać suka sukinsyn chuj'.split()}
DOMAIN = {'travel': '여행', 'survival': '여행', 'life': '생활', 'love': '연애', 'friends': '친구·문화', 'culture': '친구·문화', 'work': '일·공부', 'study': '일·공부'}
N = lambda n: f'{n:,}'
E = html.escape

rows = list(csv.DictReader(open(f'{R}/../data/cliff/pl_lemma_levels_20261201.csv', encoding='utf-8')))
words_all = [r['word'] for r in rows]; freq_all = [int(r['freq']) for r in rows]
rank = {w: i + 1 for i, w in enumerate(words_all)}


def cut(pop):
    lv = CL.levels(freq_all[:pop])[:4]      # L0·L1·L2·L3 (소수언어는 L4 없음). 공용 도구가 12-03 부터 L0 를 하나로 준다
    e = [x for _, x in lv]
    return [e[0]] + e                       # [0]·[1] 둘 다 L0 끝 — 아래 코드의 자리 번호(1=L0 … 4=L3)를 그대로 쓰려고


ends = cut(POP); f = freq_all[:POP]; tot = sum(f)
# 구간은 L0·L1·L2·L3 넷(12-03 전 언어: L0A·L0B 구분 없음). ends[0] 은 옛 L0A 끝이라 쓰지 않는다 — 띠 끝값은 BE.
NAMES = ['L0', 'L1', 'L2', 'L3']; COL = ['c0', 'c2', 'c3', 'c5']
BE = ends[1:]; starts = [0] + BE[:-1]
f2l = json.load(open(f'{R}/../data/cliff/form_lemma_pl.json', encoding='utf-8'))['map']
ko = {r['word']: r['ko'] for r in csv.DictReader(open(f'{R}/assets/data/freq/cliff_words_pl.csv', encoding='utf-8'))}


def toks(text):
    out = []
    for w in re.findall(r'[a-ząćęłńóśźż]+', re.sub(r'\{[a-z_|]+\}', ' ', text).lower()):
        l = f2l.get(w)
        if l == '': continue                     # 이름
        out.append(rank.get(l, 10 ** 9) if l else 10 ** 9)
    return out


eps = [json.load(open(p, encoding='utf-8')) for p in sorted(glob.glob(f'{R}/assets/data/dialogues/R*/*/*.json'))]
conv = [r for d in eps for t in d['turns'] for r in toks(t['es'])]
conv_set = set(conv)
l0s = json.load(open(f'{R}/assets/data/sentences/pl_l0_sentences.json', encoding='utf-8'))['sentences']
l0_set = {r for s in l0s for r in toks(s['pl'])}
dom = {}
for d in eps: dom[DOMAIN[d['island']]] = dom.get(DOMAIN[d['island']], 0) + 1

# 레벨별 낱말
LV = [('L0', 'c0', 0, ends[1]), ('L1', 'c2', ends[1], ends[2]), ('L2', 'c3', ends[2], ends[3]), ('L3', 'c5', ends[3], ends[4])]


def level_words(a, b):
    ws = [i for i in range(a + 1, b + 1)]
    return [i for i in ws if words_all[i - 1] not in DROP], [i for i in ws if words_all[i - 1] in DROP]


def meter(c, n, d):
    p = round(n * 100 / d) if d else 0
    return f'<td class="m"><div class="mt"><span class="{c}" style="width:{min(p, 100)}%"></span></div><span class="mv">{N(n)}/{N(d)} · {p}%</span></td>'


# 새 회화(12-03 새 순서) — Claude 밑글 → 젬마 변형 → Claude 검토 → Gemini 검수 → 저장(data/review/new/final). 앱·서버·음성에는 아직 넣지 않았다
REVIEW_URL = 'https://claude.ai/artifact/StaJeuQ4E3DvhEYEueiv7E'
NEWD = f'{R}/data/review/new'
clog = [l.rstrip('\n').split('\t') for l in open(f'{NEWD}/check_log.tsv', encoding='utf-8') if l.strip() and not l.startswith('#')] if os.path.exists(f'{NEWD}/check_log.tsv') else []
checked = set(re.findall(r'@@@ (L\d-\d\d)', ''.join(open(q, encoding='utf-8').read() for q in glob.glob(f'{NEWD}/check/*.md'))))
def rstat(lv):
    ps = sorted(glob.glob(f'{NEWD}/final/{lv}-*.md')); src = {'젬마': 0, '젬마+Claude': 0, '밑글': 0}
    for q in ps:
        for l in open(q, encoding='utf-8'):
            if re.match(r'\d+ \|', l): src[l.rstrip('\n').split('|')[-1].strip()] += 1
    lg = [x for x in clog if x[0].startswith(lv)]
    return {'n': len(ps), 'lines': sum(src.values()), 'src': src, 'checked': sum(os.path.basename(q)[:-3] in checked for q in ps),
            'found': len(lg), 'applied': sum(x[3].startswith('반영') for x in lg), 'ok': 0}
RS = {lv: rstat(lv) for lv in ('L1', 'L2')}
ncov = json.load(open(f'{NEWD}/coverage.json', encoding='utf-8')) if os.path.exists(f'{NEWD}/coverage.json') else {'episodes': 0, 'bands': []}

# ① 레벨의 뜻과 회화 목표
dom_txt = ' · '.join(f'{k} {v}' for k, v in sorted(dom.items(), key=lambda x: -x[1]))
s1 = f'''<section><h2>레벨의 뜻과 회화 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">뜻</th><th style="text-align:left">형식</th><th>지금 있는 것</th><th style="text-align:left">새로 쓰는 회화 / 목표</th><th style="text-align:left">음성</th></tr></thead><tbody>
<tr><th><span class="dot c0"></span>L0</th><td class="tx">화자들이 가장 많이 쓰는 문장</td><td class="tx">자주 쓰는 문장</td><td>문장 {len(l0s)}개</td><td class="m">—</td><td class="tx">기기 음성(TTS)</td></tr>
<tr><th><span class="dot c2"></span>L1</th><td class="tx">챗으로 갈 수 있는 교두보</td><td class="tx">짧은 채팅(8턴)</td><td>0편<span class="sub">앱 0 · 써서 저장 {RS['L1']['n']}</span></td>{meter('c2', RS['L1']['n'], 20)}<td class="tx">기기 음성(TTS)</td></tr>
<tr><th><span class="dot c3"></span>L2</th><td class="tx">친구를 만들 수 있는 교두보</td><td class="tx">연애 위주의 긴 채팅·대화(12턴)</td><td>0편<span class="sub">앱 0 · 써서 저장 {RS['L2']['n']}</span></td>{meter('c3', RS['L2']['n'], 30)}<td class="tx">기기 음성(TTS)</td></tr>
<tr><th><span class="dot c5"></span>L3</th><td class="tx">일상 회화 가능</td><td class="tx">장면 회화, 주제별(턴 수 제한 없음)</td><td>{len(eps)}편<span class="sub">옛 {len(eps)} · 새 0</span></td><td class="m">—</td><td class="tx">기기 음성(TTS)</td></tr>
</tbody></table></div>
<p class="mut" style="margin-top:10px">폴란드어는 L3까지입니다. 옛 회화 {len(eps)}편은 장면을 먼저 정하고 쓴 것이라 우선 모두 L3에 두었습니다. 구간이 정해지면 쓸 만한 편만 L1·L2에 남깁니다. L1 20편과 L2 30편은 새로 썼고 지금 리뷰 중입니다. 「새로 쓰는 회화 / 목표」는 리뷰에서 통과한 편만 셉니다(앱에는 통과한 뒤에 넣습니다). L3 주제별 편 수(주제 묶음은 임시): {dom_txt}.</p></section>'''

# ② 레벨별 낱말 목표
r2 = []
met_so_far = set(l0_set)
for name, c, a, b in LV:
    learn, drop = level_words(a, b)
    if name == 'L3': met_so_far |= conv_set
    met = sum(1 for i in learn if i in met_so_far); anyw = sum(1 for i in learn if i in conv_set or i in l0_set)
    now = f'문장 {len(l0s)}개' if name == 'L0' else ('0편' if name in ('L1', 'L2') else f'{len(eps)}편')
    plan = now if name == 'L0' else ('20편<span class="sub">옛 0 + 새 20</span>' if name == 'L1' else '30편<span class="sub">옛 0 + 새 30</span>' if name == 'L2' else f'{len(eps)}편<span class="sub">그대로</span>')
    goal = round(len(learn) * .95)
    r2.append(f'<tr><th><span class="dot {c}"></span>{name}</th><td>{now}</td><td>{plan}</td><td>{N(len(learn))}</td><td>{len(drop)}</td><td>{N(goal)}</td>{meter(c, met, goal)}<td>{N(max(0, goal - met))}</td>{meter(c, anyw, len(learn))}</tr>')
s2 = f'''<section><h2>레벨별 낱말 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th>회화 편 수(지금)</th><th>회화 편 수(예정)</th><th>학습 낱말</th><th>제외</th><th>목표(95%)</th><th style="text-align:left">그 레벨까지 배우면서 만나는 낱말 / 목표</th><th>더 넣을 낱말</th><th style="text-align:left">전체 회화 어디에든 나오는 낱말</th></tr></thead><tbody>{''.join(r2)}</tbody></table></div>
<p class="mut" style="margin-top:10px">「그 레벨까지 배우면서 만나는 낱말」은 L0 문장과 그 레벨까지의 회화를 모두 공부한 사람이 그 레벨 낱말 가운데 한 번이라도 본 낱말 수입니다. L1·L2 회화가 아직 없어서 L1·L2 줄은 L0 문장에서 만나는 낱말만 센 값입니다. 목표 95%는 다른 언어의 기준을 그대로 적은 것이고, 폴란드어에도 둘지는 아직 정하지 않았습니다. 오른쪽 칸은 L0 문장과 회화 {len(eps)}편 어디에든 나오는 낱말 수입니다. 뜻은 앱 단어장에 있는 낱말만 붙어 있습니다.</p></section>'''

# ③ 구간 표
bars_n = ''.join(f'<span class="{COL[i]}" style="flex:{BE[i] - starts[i]}" title="{NAMES[i]}"></span>' for i in range(4))
share = [sum(f[starts[i]:BE[i]]) / tot * 100 for i in range(4)]
bars_s = ''.join(f'<span class="{COL[i]}" style="flex:{share[i]:.1f}" title="{NAMES[i]}"><b>{NAMES[i]}</b></span>' for i in range(4)) + f'<span class="rest" style="flex:{100 - sum(share):.1f}"></span>'
r3 = []
for i in range(4):
    n = BE[i] - starts[i]; cum = sum(f[:BE[i]]) / tot * 100; known = sum(r <= BE[i] for r in conv) / len(conv) * 100
    r3.append(f'<tr><th><span class="dot {COL[i]}"></span>{NAMES[i]}</th><td>{N(starts[i] + 1)}~{N(BE[i])}위</td><td>{N(n)}</td><td>{share[i]:.1f}%p</td><td>{cum:.1f}%</td><td>{share[i] / n * 100:.1f}</td><td class="grp">{known:.1f}%</td></tr>')
r3.append(f'<tr><th><span class="dot c4"></span>학습범위 밖</th><td>{N(ends[4] + 1)}위~</td><td>{N(POP - ends[4])}</td><td>{100 - sum(share):.1f}%p</td><td>100%</td><td>{(100 - sum(share)) / (POP - ends[4]) * 100:.1f}</td><td class="grp">100%</td></tr>')
fr = lambda i: N(freq_all[i - 1])
feat = [
    ('L0', 'c0', '말의 뼈대', f'부정·의문·대답, 인칭 대명사, 전치사와 가장 흔한 동사(być · mieć · wiedzieć · móc · chcieć), 때·이유·정도를 말하는 틀과 인사. 여기까지가 「자주 쓰는 문장」으로 배우는 범위입니다. 낱말 하나가 {fr(1)}~{fr(ends[1])}번 나옵니다.', 'nie · być · to · się · co · jak · mieć · chcieć · dobrze · jeszcze · bo · też · dziękować · przepraszać'),
    ('L1', 'c2', '기본 동사·형용사', f'오고 가기·듣기·일하기 같은 동작, 가족·시간, 기분을 말하는 낱말. 완료·미완료 짝(robić/zrobić)이 따로 들어옵니다. {fr(ends[1] + 1)}~{fr(ends[2])}번.', 'chyba · pójść · wrócić · słyszeć · pracować · przyjaciel · gotowy · zadzwonić · znowu'),
    ('L2', 'c3', '생활 낱말', f'사람 사이의 일, 몸·집·탈것, 설명하고 부탁하는 동사. {fr(ends[2] + 1)}~{fr(ends[3])}번.', 'opowiedzieć · auto · kawałek · babcia · żart · sprzedawać · głodny · adres · tańczyć'),
    ('L3', 'c5', '장면 낱말', f'일터·돈·감정·사건을 말하는 낱말과 장면마다 다른 물건 이름. {fr(ends[3] + 1)}~{fr(ends[4])}번이라 회화 한 편에 한두 번만 나옵니다.', 'umówić · kosztować · projekt · kolor · gotować · podróż · spokojny · kuzyn · mięso · biurko'),
]
feat_rows = ''.join(f'<tr><th><span class="dot {c}"></span>{n}</th><td class="tx"><b>{t}</b></td><td class="tx">{d}</td><td class="tx" lang="pl">{x}</td></tr>' for n, c, t, d, x in feat)
opt = []
for pop in (2000, 3000, 5000):
    e = cut(pop); cov = sum(freq_all[:e[4]]) / (sum(freq_all[:POP]) / 0.946) * 100
    mark = ' <span class="sub">이 페이지의 값</span>' if pop == POP else ''
    opt.append(f'<tr><th>{N(pop)}개{mark}</th><td>{N(e[1])}</td><td>{N(e[2])}</td><td>{N(e[3])}</td><td>{N(e[4])}</td><td>{e[1]} · {e[2] - e[1]} · {e[3] - e[2]} · {e[4] - e[3]}</td><td>{sum(r <= e[4] for r in conv) / len(conv) * 100:.1f}%</td></tr>')
s3 = f'''<h1 style="margin-top:14px">절벽구간</h1>
<section><h2>구간 — L0 · L1 · L2 · L3</h2>
<div class="bars" style="margin-top:6px"><span class="lab">낱말 수</span><div class="bar">{bars_n}</div><span class="lab">덮는 몫</span><div class="bar">{bars_s}</div></div>
<div class="tw" style="margin-top:14px"><table><thead><tr><th>구간</th><th>빈도 순위</th><th>낱말 수</th><th>덮는 몫</th><th>전체 누적</th><th>낱말 100개당 %p</th><th class="grp">지금 회화 {len(eps)}편에서 아는 낱말(누적)</th></tr></thead><tbody>{''.join(r3)}</tbody></table></div>
<h2 style="margin-top:22px">고를 안 — 구간은 아직 정하지 않았습니다</h2>
<div class="tw"><table><thead><tr><th>100%로 놓는 낱말 수</th><th>L0 끝</th><th>L1 끝</th><th>L2 끝</th><th>L3 끝 = 학습 범위</th><th>낱말 수 L0 · L1 · L2 · L3</th><th class="grp">L3까지 알면 지금 회화에서 아는 낱말</th></tr></thead><tbody>{''.join(opt)}</tbody></table></div>
<p class="mut" style="margin-top:10px">끊는 법은 세 줄 모두 같고, 100%로 놓는 낱말 수만 다릅니다. 이 페이지의 표·그래프·낱말 목록은 {N(POP)}개로 계산한 임시 값입니다.</p>
<h2 style="margin-top:22px">구간별 특징</h2><div class="tw"><table><thead><tr><th>구간</th><th style="text-align:left">성격</th><th style="text-align:left">어떤 낱말인가</th><th style="text-align:left">보기</th></tr></thead><tbody>{feat_rows}</tbody></table></div>
<p class="mut" style="margin-top:10px">학습 범위는 1~{N(ends[4])}위이고, 그 뒤는 학습범위 밖입니다. 낱말은 기본형으로 셉니다(격·인칭·시제로 바뀐 모양은 한 낱말). 사람·땅 이름과 사전에 없는 말은 셈에서 뺐습니다.</p>
<p class="mut" style="margin-top:6px">끊는 법: L0는 전체의 60%. L1은 L0를 뺀 나머지의 55%. L2 · L3는 L0 · L1을 뺀 나머지의 60%까지를 덮는 몫이 같게 둘로 나눈 것. 「전체」는 자주 쓰는 기본형 {N(POP)}개의 등장 횟수 합입니다.</p></section>'''


# ④ 그래프
def graph(title, start, segs, note, legend):
    """start = 0부터 센 첫 순위 위치, segs = [(끝 순위, 색, 라벨)], 마지막은 그 뒤(c4)"""
    X0, X1, Y0, Y1 = 44, 706, 266, 16
    base = sum(f[start:]); n = SHOW_X - start
    cum = [0.0]; s = 0
    for i in range(start, SHOW_X):
        s += f[i]; cum.append(s / base * 100)
    X = lambda k: X0 + k / n * (X1 - X0); Y = lambda v: Y0 - v / 100 * (Y0 - Y1)
    o = [f'<svg viewBox="0 0 720 300" role="img" aria-label="{E(title)}">']
    for g in range(0, 101, 20):
        o.append(f'<line x1="{X0}" x2="{X1}" y1="{Y(g):.1f}" y2="{Y(g):.1f}" class="g"/><text x="38" y="{Y(g) + 4:.1f}" class="ax" text-anchor="end">{g}%</text>')
    step = max(1, n // 1400); prev = 0
    bounds = [(e - start, c, lab) for e, c, lab in segs] + [(n, 'c4', None)]
    for k1, c, lab in bounds:
        ks = list(range(prev, k1, step)) + [k1]
        pts = f'{X(prev):.1f},{Y0:.1f} ' + ' '.join(f'{X(k):.1f},{Y(cum[k]):.1f}' for k in ks) + f' {X(k1):.1f},{Y0:.1f}'
        o.append(f'<polygon points="{pts}" fill="var(--{c})" opacity=".8"/>')
        if lab:
            o.append(f'<line x1="{X(k1):.1f}" x2="{X(k1):.1f}" y1="{Y(cum[k1]) - 22:.1f}" y2="{Y0:.1f}" class="cut"/><text x="{X(k1):.1f}" y="{Y(cum[k1]) - 26:.1f}" class="ax" text-anchor="middle">{N(k1 + start)}위 · {cum[k1]:.0f}%</text>')
        prev = k1
    o.append('<polyline points="' + ' '.join(f'{X(k):.1f},{Y(cum[k]):.1f}' for k in range(1, n + 1, step)) + '" fill="none" stroke="var(--fg)" stroke-width="1.6"/>')
    ticks = [start + 1] + [t for t in (1000, 2000, 3000) if t > start + 150]
    for t in ticks:
        o.append(f'<text x="{X(t - start):.1f}" y="288" class="ax" text-anchor="middle">{N(t)}위</text>')
    o.append('</svg>')
    return f'<section><h2>{title}</h2><div class="fig">{"".join(o)}<div class="leg">{legend}</div></div>\n<p class="mut" style="margin-top:8px">{note}</p></section>'


lg = lambda *xs: ''.join(f'<span><span class="dot {c}"></span>{t}</span>' for c, t in xs)
c_l0 = sum(f[:ends[1]]) / tot * 100; c_l1 = sum(f[:ends[2]]) / tot * 100
s4 = graph('그래프 1 — L0 포함, 전체 낱말로', 0, [(ends[1], 'c0', 1)], f'세로는 전체 대사에서 차지하는 누적 몫입니다. 낱말 {ends[1]}개가 {c_l0:.0f}%를 덮습니다.', lg(('c0', 'L0'), ('c4', '그 뒤')))
s4 += '\n' + graph(f'그래프 2 — L0 제외, {N(ends[1] + 1)}위부터 남은 낱말로', ends[1], [(ends[2], 'c2', 1)], f'L0가 덮는 {c_l0:.0f}%를 빼고 남은 {100 - c_l0:.0f}%를 100%로 놓았습니다. 그 55%에 닿는 {N(ends[2])}위가 L1의 끝입니다.', lg(('c2', 'L1'), ('c4', '그 뒤')))
s4 += '\n' + graph(f'그래프 3 — L0 · L1 제외, {N(ends[2] + 1)}위부터 남은 낱말로', ends[2], [(ends[3], 'c3', 1), (ends[4], 'c5', 1)], f'L0 · L1이 덮는 {c_l1:.0f}%를 빼고 남은 {100 - c_l1:.0f}%를 100%로 놓았습니다. 30%와 60%에서 끊어 L2 · L3가 됩니다.', lg(('c3', 'L2'), ('c5', 'L3'), ('c4', '학습범위 밖')))


# ⑤ 낱말 목록
def tile(i, out=False):
    w = words_all[i - 1]
    if w in DROP: return f'<li class="x"><span class="rk">{i}</span><span class="vi" lang="pl">{E(w)}</span><span class="ko">{DROP[w]}</span></li>'
    if out: return f'<li class="x"><span class="rk">{i}</span><span class="vi" lang="pl">{E(w)}</span></li>'
    k = ko.get(w, '')
    return f'<li><span class="rk">{i}</span><span class="vi" lang="pl">{E(w)}</span><span class="rd">{E(to_rd(w))}</span>' + (f'<span class="ko">{E(k)}</span>' if k else '') + '</li>'


det = []; n_drop = 0
for i in range(4):
    learn, drop = level_words(starts[i], BE[i]); n_drop += len(drop)
    det.append(f'<details class="lv"><summary><span class="dot {COL[i]}"></span><b>{NAMES[i]}</b><span class="sm">{N(starts[i] + 1)}~{N(BE[i])}위 · 학습 {N(len(learn))}개' + (f' · 제외 {len(drop)}개' if drop else '') + f'</span></summary><ul class="tiles">{"".join(tile(k) for k in range(starts[i] + 1, ends[i] + 1))}</ul></details>')
det.append(f'<details class="lv"><summary><span class="dot c4"></span><b>학습범위 밖</b><span class="sm">{N(ends[4] + 1)}위~ · {N(POP - ends[4])}개 · 지우지 않고 둠(앞 400개만 보임)</span></summary><ul class="tiles">{"".join(tile(k, True) for k in range(ends[4] + 1, ends[4] + 401))}</ul></details>')
s5 = f'''<section><h2>낱말 목록 — {N(ends[4])}위가 기준</h2>
<p class="mut">학습 범위 안에서 가르치지 않을 낱말 {n_drop}개는 지우지 않고 「○○로 제외」라고 적었고, {N(ends[4] + 1)}위부터는 「학습범위 밖」으로 두었습니다. 제외 표시는 욕설·성 관련 낱말만 손으로 고른 것입니다. 기본형 묶기는 사전으로 자동 처리해서 잘못 묶인 낱말이 남아 있을 수 있습니다. 뜻이 비어 있는 낱말은 아직 뜻풀이를 만들지 않은 것이고, 독음은 규칙으로 붙였습니다.</p>
<div style="margin-top:14px">{"".join(det)}</div></section>'''

sample = open(os.path.expanduser('~/talkverse/_shared/cliff_progress_sample_vi.html'), encoding='utf-8').read()
css = re.findall(r'<style>.*?</style>', sample, re.S)
css[0] = css[0].replace('</style>', 'a{color:var(--c5)}</style>')
css[0] = css[0].replace('--vi:"Be Vietnam Pro","Noto Sans KR",system-ui,sans-serif', '--vi:"Noto Sans","Noto Sans KR",system-ui,sans-serif')
now = datetime.datetime.now()
head = f'''<!DOCTYPE html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>폴란드어 절벽구간과 진행률</title>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Sans:wght@400;600;800&family=Noto+Sans+KR:wght@400;500;700;900&display=swap">
{css[0]}
{css[1]}</head><body><main>
<header><h1>폴란드어 절벽구간과 진행률</h1>
<p class="mut">{now.year}년 {now.month}월 {now.day}일 기준입니다. 절벽구간은 아직 정하지 않았고, 이 페이지는 임시 값(L0 1~{ends[1]}위 · L1 ~{N(ends[2])} · L2 ~{N(ends[3])} · L3 ~{N(ends[4])}위, 기본형 단위)으로 회화와 낱말이 어디까지 됐는지 정리한 것입니다. 아래쪽에 고를 안과 구간을 끊은 방법, 그래프, 낱말 목록을 붙였습니다. 회화는 {len(eps)}편입니다.</p></header>
'''
def rrow(lv, c, form, goal):
    r = RS[lv]; sc = r['src']
    return (f'<tr><th><span class="dot {c}"></span>{lv}</th><td class="tx">{form}</td>' + meter(c, r['n'], goal) + f'<td>{r["lines"]}줄</td><td>{sc["젬마"]} · {sc["젬마+Claude"]} · {sc["밑글"]}</td>'
            + meter(c, r['checked'], r['n']) + f'<td>{r["found"]}줄 · {r["applied"]}줄</td><td>0편</td></tr>')
tot_n = RS['L1']['n'] + RS['L2']['n']
cc = {'L0': 'c0', 'L1': 'c2', 'L2': 'c3', 'L3': 'c5'}
cov_rows = ''.join(f'<tr><th><span class="dot {cc[b["band"]]}"></span>{b["band"]}</th><td>{N(b["words"])}</td>' + meter(cc[b['band']], b['new'], b['words']) + meter(cc[b['band']], b['with_l0'], b['words']) + '</tr>' for b in ncov['bands'])
sR = f'''<section><h2>새 회화 — 쓴 편과 검수</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">형식</th><th style="text-align:left">써서 저장한 편 / 목표</th><th>줄 수</th><th>젬마 그대로 · 젬마를 고침 · 밑글</th><th style="text-align:left">Gemini 검수를 마친 편</th><th>Gemini 지적 · 반영</th><th>앱에 넣은 편</th></tr></thead><tbody>
<tr><th><span class="dot c0"></span>L0</th><td class="tx">자주 쓰는 문장</td><td class="m"><span class="mv">문장 {len(l0s)}개</span></td><td>—</td><td>—</td><td class="m"><span class="mv">Claude가 한 번 훑음</span></td><td>—</td><td>{len(l0s)}문장</td></tr>
{rrow('L1', 'c2', '짧은 채팅(8턴)', 20)}{rrow('L2', 'c3', '연애 위주의 긴 채팅·대화(12턴)', 30)}</tbody></table></div>
<p class="mut" style="margin-top:10px">새 회화 {tot_n}편은 Claude가 밑글을 쓰고, 젬마가 줄마다 두 가지로 바꿔 쓴 것 가운데 뜻과 핵심 표현이 그대로인 쪽을 골랐습니다. 쓸 만한 변형이 없는 줄은 밑글을 그대로 두었습니다. 그 뒤 Gemini가 원어민 교정자 역할로 전편을 검수했습니다. 편마다 남성 화자판(Alex)과 여성 화자판(Stella)이 있습니다. 아직 저장만 했고 앱·음성에는 넣지 않았습니다.</p>
<h2 style="margin-top:22px">구간별 커버률</h2>
<div class="tw"><table><thead><tr><th>구간</th><th>낱말 수</th><th style="text-align:left">새 회화 {ncov['episodes']}편에 나온 낱말</th><th style="text-align:left">L0 자주 쓰는 문장까지 합쳐</th></tr></thead><tbody>{cov_rows}</tbody></table></div>
<p class="mut" style="margin-top:10px">구간 낱말(기본형) 가운데 한 번이라도 나온 것의 몫입니다. 새 회화는 L1·L2 수준으로 썼기 때문에 L3 낱말은 우연히 들어간 것뿐입니다.</p></section>'''
out = head + s1 + '\n' + sR + '\n' + s2 + '\n' + s3 + '\n' + s4 + '\n' + s5 + '\n</main></body></html>\n'
dst = f'{R}/../data/cliff/artifact/index.html'
open(dst, 'w', encoding='utf-8').write(out)
print('ends', ends, 'size', len(out), 'conv tokens', len(conv), 'drop', n_drop)
