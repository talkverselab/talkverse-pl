"""회화 음성 공통(폴란드어): 감정 계획 + 편 JSON → 턴별 남성판·여성판(본문 넷 + 읽을 조각). 한국어앱 tools/tts/ttslib.py 와 같은 구조.
D1 audio_lines 열: text = 폴란드어 본문(남성판 es, 여성판 es_f), reading = 빈 값, rd = 한글 독음, ko = 한국어 뜻.
모든 턴에 m·f 두 판, 판마다 본문과 mp4 하나. 계획의 턴 f 는 es_f 가 있는 턴의 여성판 조각."""
import glob, json, os, re
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
V = json.load(open(f'{R}/data/tts/voices.json', encoding='utf-8'))
EP = {os.path.basename(p)[:-5]: p for p in glob.glob(f'{R}/assets/data/dialogues/*/*/*.json')}
SIL = re.compile(r'[\s….,!?~]|\([^)]*\)')
ENGINE = os.environ.get('TTS_ENGINE', 'moss')   # vox = 문장도 2060 VoxCPM2(참고 음성 복제, 언어 칸 없음) — 12-13 hi 85149f4·tr 8e8bb89·pt 503f922 이식


def lang():
    """문장 작업의 언어 칸 — MOSS 는 'Polish', VoxCPM2(TTS_ENGINE=vox)는 없음."""
    return {} if ENGINE == 'vox' else {'language': 'Polish'}


def fill(s, g, key):
    for k, x in V['fill'].items():
        s = s.replace(k, (x.get(g) or x)[key])
    return s


def turns(ep):
    """[{num, speaker, m:{voice,text,reading,rd,ko,segs:[(감정,읽기)]}, f:{…}, same:bool}]"""
    P = json.load(open(f'{R}/data/tts/plan/{ep}.json', encoding='utf-8')); d = json.load(open(EP[ep], encoding='utf-8'))
    out = []
    for t in d['turns']:
        T = P['turns'][str(t['num'])]; row = {'num': t['num'], 'speaker': t['speaker']}
        for g in 'mf':
            X = (T.get('f') or {}) if g == 'f' else {}
            segs = [(s[0], fill(s[-1], g, 'text').strip()) for s in (X.get('segs') or T['segs'])]
            segs = [s for s in segs if SIL.sub('', s[1])]
            fem = g == 'f' and t.get('es_f')
            row[g] = {'voice': ('am' if g == 'm' else 'af') if t['speaker'] == 'A' else P['cast'][t['speaker']],
                      'text': fill(t['es_f'] if fem else t['es'], g, 'text'), 'reading': '',
                      'rd': fill(t['rd_f'] if fem else t['rd'], g, 'rd'), 'ko': fill(t['ko'], g, 'ko'), 'segs': segs}
        if not row['m']['segs'] or not row['f']['segs']:
            continue
        row['same'] = row['m']['voice'] == row['f']['voice'] and row['m']['segs'] == row['f']['segs']
        out.append(row)
    return out


def seg_files(ep):
    """생성할 조각 [(파일이름, 목소리, 감정, 읽기)] — 두 판이 같으면 c 하나, 다르면 m·f."""
    out = []
    for r in turns(ep):
        for tag in (['c'] if r['same'] else ['m', 'f']):
            x = r['m' if tag == 'c' else tag]
            for i, (emo, text) in enumerate(x['segs']):
                out.append((f"{r['num']:02d}_{i}_{tag}.wav", x['voice'], emo, text))
    return out


def planned():
    return sorted(os.path.basename(p)[:-5] for p in glob.glob(f'{R}/data/tts/plan/*.json') if os.path.basename(p)[:-5] in EP)
