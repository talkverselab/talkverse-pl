#!/usr/bin/python3
"""회화 파일의 감정 → 감정 계획 data/tts/plan/<편id>.json 자동 생성(감정을 손으로 다시 적지 않는다).
  python3 tools/tts/plan_from_dialogue.py [--write-back] [편id...]   (없으면 emotion·segs 가 있는 편 전부)
턴: emotion(한 감정) 또는 segs([[감정, 본문]...], 감정이 바뀔 때). 여성판 es_f 가 있고 segs 로 나눈 턴은 segs_f 도 쓴다(한 감정이면 자동).
목소리: 편의 cast 가 있으면 그것, 없으면 speakers 이름을 CAST 에서 찾는다. 찾지 못하면 멈춘다(빈 값으로 만들지 않음).
--write-back: 이미 있는 계획의 감정을 회화 파일 쪽으로 옮긴다(기존 편 한 번)."""
import json, os, sys
import ttslib as L
CAST = {'Kasia': 'kasia', 'Ola': 'ola', 'Kuba': 'kuba', 'Marek': 'marek', 'Babcia': 'babcia', 'Zofia': 'babcia', 'Halina': 'woman_o', 'Tomasz': 'man_m', 'Jerzy': 'man_o',
        'Agnieszka': 'woman_m', 'Wojtek': 'man_y', 'Krzysztof': 'man_m', 'Magda': 'woman_y', 'Sprzedawczyni': 'woman_m', 'Kelner': 'man_m', 'Kelnerka': 'woman_y'}
# 12-13 새 회화 50편(r?_*_n??)의 B 이름표 45개(VoxCPM2 준비 때 보충) — 모두 20대 또래: 여자 kasia·ola·woman_y, 남자 kuba·marek·man_y 를 편 순서대로 돌려 씀
CAST.update({'Zuza': 'kasia', 'Natalia': 'ola', 'Maja': 'woman_y', 'Hania': 'kasia', 'Filip': 'kuba', 'Karolina': 'ola', 'Lena': 'woman_y', 'Kamil': 'marek', 'Agata': 'kasia', 'Zosia': 'ola', 'Marta': 'woman_y', 'Julia': 'kasia', 'Ewa': 'ola', 'Iga': 'woman_y', 'Dawid': 'man_y', 'Weronika': 'kasia', 'Tomek': 'kuba', 'Ania': 'ola', 'Daria': 'woman_y', 'Sylwia': 'kasia', 'Paulina': 'ola', 'Igor': 'marek', 'Gosia': 'woman_y', 'Monika': 'kasia', 'Dominika': 'ola', 'Adam': 'man_y', 'Nikola': 'woman_y', 'Emilia': 'kasia', 'Iza': 'ola', 'Ela': 'woman_y', 'Krzysiek': 'kuba', 'Hanna': 'kasia', 'Milena': 'ola', 'Kinga': 'woman_y', 'Mateusz': 'marek', 'Ada': 'kasia', 'Bartek': 'man_y', 'Justyna': 'ola', 'Patrycja': 'woman_y', 'Marcelina': 'kasia', 'Oliwia': 'ola', 'Szymon': 'kuba', 'Klaudia': 'woman_y', 'Beata': 'kasia', 'Robert': 'marek'})

# 12-25 역할 이름표 → 흔한 이름(사용자 「조연 이름 규칙」) — 목소리는 옛 이름표 때 계획 그대로
CAST.update({"Bożena": "woman_m", "Urszula": "woman_m", "Paweł": "man_m", "Klara": "woman_y", "Teresa": "woman_m", "Renata": "woman_m", "Joanna": "woman_m", "Józef": "man_o", "Aleksandra": "woman_y", "Andrzej": "man_m", "Elżbieta": "woman_m", "Wiktoria": "woman_m", "Lucyna": "woman_m", "Grażyna": "woman_o", "Pani Jadwiga": "babcia", "Iwona": "woman_m", "Dorota": "woman_o", "Grzegorz": "man_m", "Kamila": "woman_y", "Babcia Zofia": "babcia", "Antek": "man_y", "Pani Małgorzata": "woman_m"})


def cast(d):
    c = {}
    for k, name in d['speakers'].items():
        if k != 'A':
            v = d.get('cast', {}).get(k) or CAST.get(name)
            if not v:
                sys.exit(f"{d['id']}: 화자 {k}={name} 목소리 없음 — 편에 cast 를 적을 것")
            c[k] = v
    return c


def turn(t):
    segs = t.get('segs') or [[t['emotion'], t['es']]]
    T = {'segs': segs}
    if t.get('es_f'):
        f = t.get('segs_f') or ([[segs[0][0], t['es_f']]] if len(segs) == 1 else None)
        if not f:
            sys.exit(f"턴 {t['num']}: 나뉜 턴의 여성판 segs_f 없음")
        T['f'] = {'segs': f}
    return T


def write_back(ep):
    P = json.load(open(f'{L.R}/data/tts/plan/{ep}.json', encoding='utf-8')); p = L.EP[ep]; d = json.load(open(p, encoding='utf-8'))
    for t in d['turns']:
        T = P['turns'][str(t['num'])]
        if len(T['segs']) == 1:
            t['emotion'] = T['segs'][0][0]
        else:
            t['segs'] = T['segs']
            if T.get('f'):
                t['segs_f'] = T['f']['segs']
    open(p, 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=1) + '\n')


def main():
    a = sys.argv[1:]; back = '--write-back' in a; ids = [x for x in a if x != '--write-back'] or sorted(L.EP)
    for ep in ids:
        if back:
            write_back(ep)
        d = json.load(open(L.EP[ep], encoding='utf-8'))
        if not all(t.get('emotion') or t.get('segs') for t in d['turns']):
            print('감정 없음, 건너뜀', ep); continue
        P = {'ep': ep, 'cast': cast(d), 'turns': {str(t['num']): turn(t) for t in d['turns']}}
        json.dump(P, open(f'{L.R}/data/tts/plan/{ep}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
        print(ep, len(P['turns']), '턴')


if __name__ == '__main__':
    main()
