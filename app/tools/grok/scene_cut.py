#!/usr/bin/env python3
"""회화 장면 컷 1장(편의 대표 장면 = 컷 1)을 Grok(PC 크롬 9249, 「빠른」)에 요청해 data/review/scenes/<편id>_1.jpg 로 받는다
(2026-11-22, 영어앱 scene_cut.py 를 옮김 — 심사 준비 = 장면 컷 10장).
  /usr/bin/python3 tools/grok/scene_cut.py <편id> ...     (이미 있으면 건너뜀) → 그다음 ~/.venvs/img/bin/python tools/scene_upload.py
인물 = ../data/review/art/chars_pl_v4.jpg(캐릭터 시트 v4, 사용자 통과 2026-11-03, CHARACTERS.md). 남자판(학습자 남)만.
"""
import glob, json, os, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, 'data/review/scenes')
SHEET = os.path.join(os.path.dirname(ROOT), 'data/review/art/chars_pl_v4.jpg')
DESC = {'Kasia': '시트의 Kasia(밝은 금발 긴 땋은 머리를 어깨 앞으로·파란 눈·머스터드 니트·연청 일자 청바지·천 에코백)',
        'Ola': '시트의 Ola(다크브라운 턱선 보브·은 귀걸이·카멜 코듀로이 셔츠재킷+회색 후드·목에 필름카메라)',
        'Kuba': '시트의 Kuba(짧은 밤색 머리+짧은 수염·진녹색 플리스 집업·갈색 코듀로이 바지)',
        'Marek': '시트의 Marek(가장 키 큼·짙은 갈색 단정한 머리·둥근 안경·흰 셔츠+남색 앞치마)'}
LEARNER = '시트의 학습자(남)(갈색 곱슬머리·장밋빛 빨강 후드·차콜 조거·갈색 백팩 한쪽 어깨)'


def ep_of(eid):
    p = glob.glob(os.path.join(ROOT, f'assets/data/dialogues/R*/*/{eid}.json'))
    return json.load(open(p[0], encoding='utf-8'))


def prompt(ep):
    others = []
    for k, v in ep['speakers'].items():
        if k == 'A' or not v:
            continue
        others.append(f'{k} = ' + DESC.get(v, f'{v}(시트에 없는 단역, 같은 점토 화풍, 유니폼·명찰 글자 없음)'))
    tw = next((t['num'] for t in ep['turns'] if t.get('twist')), '')
    lines = ' / '.join(f"{t['speaker']}: {t['ko']}" for t in ep['turns'][:6])
    chat = '**채팅 장면**: 두 사람은 같은 곳에 있지 않다 — 화면을 좌우로 나눠 각자 자기 방에서 휴대폰을 보는 모습.\n' if ep.get('kind') == 'chat' else ''
    return f"""[PL-SCENE {ep['id']}] 첨부한 캐릭터 시트(폴란드어앱 고정 인물, 점토·펠트 인형)의 인물로 이 회화의 대표 장면 **1장**을 그려 주세요.
장면: {ep['scene']}
인물: A = {LEARNER}, {', '.join(others)}. 시트의 얼굴·머리·옷을 그대로.
화풍: 점토·펠트 인형, 파스텔·따뜻한 조명, 폴란드 크라쿠프 일상 배경. **그림 안에 글자·말풍선·간판 글씨·상표 없음**. **가로 3:2**.
{chat}표정과 몸짓은 크게 — 반전({tw}번 턴) 직전의 웃기거나 설레는 순간으로.
대화 흐름(그리지 말고 상황·표정만): {lines}
그림 1장만, 설명은 "완료" 한 줄."""


def main():
    os.makedirs(OUT, exist_ok=True)
    env = dict(os.environ, GROK_CDP_PORT='9249')
    for eid in sys.argv[1:]:
        out = os.path.join(OUT, f'{eid}_1.jpg')
        if os.path.exists(out):
            print('skip', eid); continue
        req = os.path.join(OUT, f'{eid}_prompt.md')
        open(req, 'w', encoding='utf-8').write(prompt(ep_of(eid)))
        r = subprocess.run(['/usr/bin/python3', os.path.join(ROOT, 'tools/grok/grok_img.py'), req, out, SHEET], env=env, capture_output=True, text=True)
        print(eid, r.returncode, (r.stdout.strip().splitlines() or [''])[-1][:120], flush=True)
        if r.returncode == 3:
            sys.exit('한도 — 멈춤')


if __name__ == '__main__':
    main()
