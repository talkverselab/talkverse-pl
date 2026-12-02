#!/usr/bin/env python3
"""Grok 을 거친 회화 JSON(status grok)마다 Gemini 검수 프롬프트를 만들고 목록(<프롬프트>\t<저장>)을 쓴다. 이미 검수한 편은 뺀다.
  python3 tools/gemini_prompts_pl.py <프롬프트 폴더> <목록.tsv> [편id ...]
그다음 /usr/bin/python3 tools/gemini_batch.py <목록.tsv> -j 1 --gap 60 (pl 자기 Gemini 크롬 포트를 GEMINI_CDP_PORT 로 — M4 9226 은 베트남어 전용, 2026-12-02)."""
import glob, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import records  # noqa: E402  작업 기록은 records.json(11-23)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = open(os.path.join(ROOT, 'tools/prompts/review_gemini_pl.md'), encoding='utf-8').read().split('```')[1].strip('\n')
OUT = os.path.join(ROOT, 'data/review/gemini')


def main():
    pdir, lst, only = sys.argv[1], sys.argv[2], set(sys.argv[3:])
    os.makedirs(pdir, exist_ok=True); os.makedirs(OUT, exist_ok=True)
    rows = []
    for f in sorted(glob.glob(os.path.join(ROOT, 'assets/data/dialogues/R*/*/*.json'))):
        d = json.load(open(f, encoding='utf-8'))
        i = d['id']
        if (only and i not in only) or (not only and records.status(i) != 'grok'): continue
        dst = os.path.join(OUT, i + '.md')
        lines = []
        for t in d['turns']:
            lines.append(f"{t['num']} {t['speaker']}: {t['es']} / {t.get('ko', '')}")
            if t.get('es_f'): lines.append(f"   ♀: {t['es_f']}")
        sp = d.get('speakers', {})
        roles = ', '.join(f"{k}={'학습자 민수(남)' if v == '{name}' else v}" for k, v in sp.items())
        p = T.format(id=i, roles=roles, scene=d.get('scene', ''), register=d.get('register', ''), twist=d.get('twist_type', ''), lines='\n'.join(lines))
        pf = os.path.join(pdir, i + '.txt')
        # 이미 검수했고 그때 보낸 글과 지금 글이 같으면 건너뜀(대사가 바뀌었으면 다시) — 파일 시각이 아니라 내용으로(11-23)
        old = open(pf, encoding='utf-8').read() if os.path.exists(pf) else None
        if os.path.exists(dst) and (old == p + '\n' or (old is None and os.path.getmtime(dst) > os.path.getmtime(f))): continue
        open(pf, 'w', encoding='utf-8').write(p + '\n')
        rows.append(f'{pf}\t{dst}')
    open(lst, 'w', encoding='utf-8').write('\n'.join(rows) + ('\n' if rows else ''))
    print(len(rows), '건')


if __name__ == '__main__':
    main()
