#!/usr/bin/env python3
"""Grok 을 거친 회화 JSON(status grok)마다 Gemini 검수 프롬프트를 만들고 목록(<프롬프트>\t<저장>)을 쓴다. 이미 검수한 편은 뺀다.
  python3 tools/gemini_prompts_pl.py <프롬프트 폴더> <목록.tsv> [편id ...]
그다음 /usr/bin/python3 tools/gemini_batch.py <목록.tsv> -j 1 --gap 60 (M4 Gemini 크롬 9226 — ssh -L 터널, vi·hu·hi 와 같이 씀)."""
import glob, json, os, sys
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
        if (only and i not in only) or (not only and d.get('status') != 'grok'): continue
        dst = os.path.join(OUT, i + '.md')
        # 검수 뒤 대사가 다시 쓰였으면(편 파일이 더 새로우면) 다시 검수(2026-11-22)
        if os.path.exists(dst) and os.path.getmtime(dst) > os.path.getmtime(f): continue
        lines = []
        for t in d['turns']:
            lines.append(f"{t['num']} {t['speaker']}: {t['es']} / {t.get('ko', '')}")
            if t.get('es_f'): lines.append(f"   ♀: {t['es_f']}")
        sp = d.get('speakers', {})
        roles = ', '.join(f"{k}={'학습자 민수(남)' if v == '{name}' else v}" for k, v in sp.items())
        p = T.format(id=i, roles=roles, scene=d.get('scene', ''), register=d.get('register', ''), twist=d.get('twist_type', ''), lines='\n'.join(lines))
        pf = os.path.join(pdir, i + '.txt'); open(pf, 'w', encoding='utf-8').write(p + '\n')
        rows.append(f'{pf}\t{dst}')
    open(lst, 'w', encoding='utf-8').write('\n'.join(rows) + ('\n' if rows else ''))
    print(len(rows), '건')


if __name__ == '__main__':
    main()
