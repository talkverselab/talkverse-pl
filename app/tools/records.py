"""편마다 작업 기록(만든 단계·검수 표시)을 앱 원고 밖에 둔다 — data/review/records.json (2026-11-23, uk 심사 점검 F).
앱 묶음·서버 공개 원고(assets/data/dialogues)에는 status·review 칸을 두지 않는다(출처·도구 이름 공개 금지).
  import records; records.get(id) → {'status':..., 'review':{...}}; records.set(id, status=..., review_key=..., review_val=...)"""
import json, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PATH = os.path.join(ROOT, 'data/review/records.json')


def load():
    try:
        return json.load(open(PATH, encoding='utf-8'))
    except FileNotFoundError:
        return {}


def save(d):
    with open(PATH, 'w', encoding='utf-8') as f:
        json.dump(d, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write('\n')


def get(i):
    return load().get(i, {})


def status(i):
    return get(i).get('status', '')


def set(i, status=None, review_key=None, review_val=None):
    d = load()
    r = d.setdefault(i, {})
    if status is not None:
        r['status'] = status
    if review_key:
        r.setdefault('review', {})[review_key] = review_val
    save(d)
