#!/usr/bin/env python3
"""회화 자동 검사 — 공통 원칙(https://talkverse.uk/talkverse/dialogue-rules/ §13 ①) + 폴란드어 특이점(docs/DIALOGUE_PL.md).

  python3 tools/check_dialogues.py [assets/data/dialogues/L1.json ...]     # 기본: dialogues/ 의 L*.json 전부
검사: 구간별 턴 수 · 턴 길이(단어·독음 음절) · 1단어 단답(R1) · 독음 유무·한글만 · 편마다 twist 정확히 1회(후반) ·
      flags 허용값 · 편 메타(purpose·domain·region·scene) · 성별 활용형 턴의 gender_m 태그 · 구간 어휘 초과(앱 단어 목록 기준, 경고).
오류가 하나라도 있으면 종료 코드 1.
"""
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "assets/data"

TURNS = {"R0": (4, 6), "R1": (6, 8), "R2": (8, 12), "R3": (12, 16), "R4": (12, 16)}
# 턴 길이 — 폴란드어 기준(단어 = 공백 단위, 독음 음절 = 한글 글자 수)
LENGTH = {"R0": (2, 6, 18), "R1": (2, 9, 24), "R2": (2, 14, 36), "R3": (1, 999, 999), "R4": (1, 999, 999)}
FLAGS_OK = {"alcohol", "profanity_mild", "jealousy", "haggle", "romance", "argument"}
PURPOSE_OK = {"daily", "travel", "exam_jlpt", "exam_other", "study_abroad", "work_japan", "media", "reading", "love", "making_friends"}
DOMAIN_OK = {"life", "friends", "love", "work", "study", "culture", "travel"}
PUNCT = "…?!,.-:;\"'()"
HANGUL = re.compile(r"[가-힣]")
NON_RD = re.compile(r"[^가-힣\s…,.?!\-]")
# 학습자(남) 성별로 바뀌는 형태 — 학습자 자신의 과거형 -łem, 학습자에게 하는 -łeś, 학습자를 부르는 pan.
# 이 형태가 있는 턴은 gender_m 태그가 있어야 성별판 치환 대상이 된다(B·C 여성 화자 자신의 -łam/-łaś 는 고정이라 제외).
GENDERED = re.compile(r"\b(\w+(łem|łeś)|pan|pana|panu)\b", re.IGNORECASE)
NOUN_LEM = set("zespołem stołem aniołem działem kościołem popiołem dołem żłobem orłem osłem węzłem".split())
VAR = re.compile(r"\{\w+\}")
PL_CHARS = re.compile(r"^[A-Za-zĄąĆćĘęŁłŃńÓóŚśŹźŻż0-9\s" + re.escape(PUNCT) + r"]+$")


def words(s: str):
    return [w for w in re.split(r"\s+", s.translate(str.maketrans("", "", PUNCT))) if w]


def vocab():
    """앱이 가르치는 단어 목록(빈도 + 주제 단어) — R1 어휘 상한의 임시 기준(절벽 코퍼스 R 열이 생기면 교체)."""
    v = set()
    with (DATA / "freq/lang_es_top.csv").open(encoding="utf-8") as f:
        for r in csv.DictReader(f):
            v.update(w.lower() for w in words(r["word"]))
    tw = json.loads((DATA / "vocab/travel_words.json").read_text(encoding="utf-8"))
    for th in tw["themes"]:
        for sec in th["sections"]:
            for w in sec["words"]:
                v.update(x.lower() for x in words(w["tx"]))
    return v


def stem_known(w: str, known: set) -> bool:
    w = w.lower()
    if w in known:
        return True
    # 굴절 — 어간 4자 이상이 목록 단어의 앞부분과 같으면 같은 단어로 본다(경고용 임시 규칙)
    return any(len(k) >= 4 and (w.startswith(k[:-1]) or k.startswith(w[:-1])) for k in known if abs(len(k) - len(w)) <= 3)


def lemma_ranks():
    """표면형 → 가장 앞선 레마 순위. 레마 절벽 CSV 의 forms 열을 쓴다(분석기 없이 레마 기준 검사)."""
    m = {}
    with (ROOT.parent / "data/cliff/pl_lemma_top5000.csv").open(encoding="utf-8") as f:
        for r in csv.DictReader(f):
            for w in {r["lemma"], *r["forms"].split()}:
                m.setdefault(w.lower(), int(r["rank"]))
    return m


NUMERALS = set("dwa dwie dwóch dwoma trzy trzech cztery czterech pięć sześć siedem osiem dziewięć dziesięć jedenaście dwanaście trzynaście czternaście piętnaście szesnaście siedemnaście osiemnaście dziewiętnaście dwadzieścia trzydzieści czterdzieści pięćdziesiąt sześćdziesiąt sto dwieście tysiąc tysiące kilka kilku wiele parę".split())
PLURAL_VERBS = set("jesteśmy jesteście są macie mają idziemy idziecie idą możemy możecie mogą chcemy chcecie chcą wiemy wiecie wiedzą robimy robicie robią mówimy mówicie mówią byliśmy byłyśmy byliście byłyście byli były będziemy będziecie będą zróbmy chodźmy idźmy".split())
POOL = [r["expr"] for r in csv.DictReader((ROOT / "data/expressions/top_expressions_pl.csv").open(encoding="utf-8"))]
CAP = {"R0": 136, "R1": 136, "R2": 218, "R3": 594, "R4": 1939}
_RANKS = {}
_ALL = set()  # 순위표 밖이라도 소문자로 쓰인 적이 있는 낱말은 일반어로 본다(아래 band_warn 에서 채움)


def band_warn(ep, turns):
    """구간 레마 밖 낱말 — 장면 낱말은 불가피해 경고로만 알린다."""
    if not _RANKS:
        _RANKS.update(lemma_ranks())
    cap = CAP.get(ep.get("level"), 1939)
    pool = {w.lower() for x in POOL for w in words(x)} | {w.lower() for x in ep.get("expressions", []) for w in words(x)}
    names = {w.lower() for v in ep.get("speakers", {}).values() for w in words(v)}
    # 대문자 낱말은 순위표에 있으면 일반어(줄 첫머리 Zupa 등), 없으면 고유명사로 보고 세지 않는다
    over = sorted({w for t in turns for w in words(VAR.sub("", t.get("es") or "")) if _RANKS.get(w.lower(), 99999) > cap and w.lower() not in pool | names and (not w[0].isupper() or w.lower() in _RANKS or w.lower() in _ALL)})
    return [f"{ep['id']}: {ep.get('level')} 레마 {cap}위 밖 {len(over)}개 — {' '.join(over)}"] if over else []


def check_file(path: Path, known: set):
    errors, warns = [], []
    d = json.loads(path.read_text(encoding="utf-8"))
    for ep in (d.get("episodes") or [d]):  # L1.json 묶음 또는 R<레벨>/<주제>/<편id>.json 한 편
        eid = ep.get("id", "?")
        level = ep.get("level")
        for k in ("purpose", "domain", "region", "scene", "level"):
            if not ep.get(k):
                errors.append(f"{eid}: 편 메타 {k} 없음")
        if ep.get("purpose") and set(ep["purpose"]) - PURPOSE_OK:
            errors.append(f"{eid}: purpose 허용값 아님 {set(ep['purpose']) - PURPOSE_OK}")
        if ep.get("domain") and set(ep["domain"]) - DOMAIN_OK:
            errors.append(f"{eid}: domain 허용값 아님 {set(ep['domain']) - DOMAIN_OK}")
        turns = ep.get("turns", [])
        n = len(turns)
        if level in TURNS:
            lo, hi = TURNS[level]
            if not lo <= n <= hi:
                errors.append(f"{eid}: {level} 턴 수 {n} (허용 {lo}~{hi})")
        twists = [t["num"] for t in turns if t.get("twist") or "twist" in (t.get("tags") or [])]
        if len(twists) != 1:
            errors.append(f"{eid}: twist {len(twists)}회 (정확히 1회)")
        elif twists[0] <= n / 2:
            errors.append(f"{eid}: twist 위치 {twists[0]}/{n} — 본론 후반이어야 함")
        if "episodes" not in d:  # 새 편 형식 — 반전 종류·표현 노출
            if ep.get("twist_type") not in ("chaos", "slip", "reveal", "emotion", "ignore"):
                errors.append(f"{eid}: twist_type 없음")
            text = " ".join(t.get("es") or "" for t in turns).lower()
            hit = [x for x in ep.get("expressions", []) if re.search(r"(?<![\wąćęłńóśźż])" + re.escape(x.lower().rstrip("?!.")) + r"(?![\wąćęłńóśźż])", text)]
            if len(hit) < 2:
                errors.append(f"{eid}: 표현 노출 {len(hit)}개 (2개 이상)")
            warns += band_warn(ep, turns)
            # 굴절 반복(사용자 지시 2026-11-08): inflect = [[기본형, 꼴1, 꼴2, ...], ...] — 꼴마다 대사에 실제로 있어야 하고, 낱말마다 다른 꼴 2개 이상
            need = 1 if ep.get("level") == "R0" else 2
            inf = ep.get("inflect") or []
            low = " ".join(t.get("es") or "" for t in turns).lower()
            ok = 0
            for row in inf:
                fs = [f for f in row[1:] if re.search(r"(?<![\wąćęłńóśźż])" + re.escape(f.lower()) + r"(?![\wąćęłńóśźż])", low)]
                if len(set(f.lower() for f in fs)) >= 2:
                    ok += 1
                missing = [f for f in row[1:] if f not in fs]
                if missing:
                    errors.append(f"{eid}: inflect {row[0]} 의 꼴 {missing} 이 대사에 없음")
            if ok < need:
                errors.append(f"{eid}: 굴절 반복 {ok}개 (레벨 {ep.get('level')} 은 {need}개 이상 — 같은 낱말을 다른 격·인칭으로)")
            if ep.get("level") in ("R0", "R1", "R2"):  # 단수 우선(굴절어 전략 A3) — 숨은 복수
                for t in turns:
                    low = [w.lower() for w in words(t.get("es") or "")]
                    # 결정 2026-11-08: 수사 2~4(+ dwoje·oba)는 레벨 1부터 통문장으로 허용, 5 이상은 레벨 3
                    small = {"dwa", "dwie", "trzy", "cztery", "oba", "obie"}
                    num = [w for w in low if w in NUMERALS and (ep.get("level") == "R0" or w not in small)]
                    pl = [w for w in low if w in PLURAL_VERBS]
                    if num or pl:
                        errors.append(f"{eid}#{t['num']}: {ep['level']} 에 복수 — 수사 {num} 복수 동사 {pl} (그래머2 레벨 3 부터)")
        unknown = set()
        for t in turns:
            tid = f"{eid}#{t['num']}"
            pl, rd = VAR.sub("", t.get("es") or ""), VAR.sub("", t.get("rd") or "")
            tags = t.get("tags") or []
            ws = words(pl)
            if not PL_CHARS.match(pl):
                errors.append(f"{tid}: 폴란드어 문장에 허용 외 문자 — '{pl}'")
            if not rd or not HANGUL.search(rd):
                errors.append(f"{tid}: 한글 독음(rd) 없음")
            elif NON_RD.search(rd):
                errors.append(f"{tid}: 독음에 한글·문장부호 외 문자 {NON_RD.findall(rd)}")
            if not t.get("ko"):
                errors.append(f"{tid}: 뜻(ko) 없음")
            if level in LENGTH:
                lo, hi, syl = LENGTH[level]
                if len(ws) < lo and t.get("ui") != "bubble" and not t.get("twist") and t is not turns[-1]:
                    errors.append(f"{tid}: {level} 1단어 단답 금지 — '{pl}'")
                if len(ws) > hi:
                    errors.append(f"{tid}: 단어 {len(ws)} > {hi}")
                if len(HANGUL.findall(rd)) > syl:
                    errors.append(f"{tid}: 독음 {len(HANGUL.findall(rd))}음절 > {syl}")
            bad = set(t.get("flags") or []) - FLAGS_OK
            if bad:
                errors.append(f"{tid}: flags 허용값 아님 {bad}")
            EMO = {"neutral", "polite", "stiff", "cheerful", "amused", "teasing", "excited", "surprised", "shout", "tsukkomi", "annoyed", "sad", "worried", "flustered", "shy", "gentle"}
            if "episodes" not in d:
                es_ = [s_[0] for s_ in (t.get("segs") or [])] or [t.get("emotion")]
                if any(e_ not in EMO for e_ in es_):
                    errors.append(f"{tid}: 감정 없음·허용 외 {es_}")
                if t.get("segs") and t.get("es_f") and not t.get("segs_f"):
                    errors.append(f"{tid}: segs 로 나눈 성별 턴에 segs_f 없음")
            if "gender_m" in tags and "episodes" not in d and not t.get("es_f"):
                errors.append(f"{tid}: gender_m 턴에 여성판 es_f 없음")
            sp = t.get("speaker")
            g_hit = [m.group(0) for m in GENDERED.finditer(pl) if m.group(0).lower() not in NOUN_LEM
                     and ((sp == "A" and m.group(0).lower().endswith("łem")) or (sp != "A" and not m.group(0).lower().endswith("łem")))]
            if g_hit and "gender_m" not in tags and "gender_none" not in tags:
                errors.append(f"{tid}: 성별 활용형(과거형 -łem/-łeś, pan/pani)인데 gender_m 태그 없음 — '{pl}'")
            for w in ws:
                if not stem_known(w, known):
                    unknown.add(w)
        if unknown:
            warns.append(f"{eid}: 앱 단어 목록 밖 어형 {len(unknown)}개 — {' '.join(sorted(unknown))}")
    return errors, warns


def main():
    args = [a for a in sys.argv[1:] if a != "--fix-rd"]
    files = [Path(a).resolve() for a in args] or sorted((DATA / "dialogues").glob("L*.json"))
    if "--fix-rd" in sys.argv:
        sys.path.insert(0, str(ROOT / "tools"))
        from rd_pl import to_rd
        for f in files:
            d = json.loads(f.read_text(encoding="utf-8"))
            for t in d.get("turns", []):
                if not t.get("rd_manual"):
                    t["rd"] = to_rd(t["es"])
                    if t.get("es_f"):
                        t["rd_f"] = to_rd(t["es_f"])
            f.write_text(json.dumps(d, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    known = vocab()
    total_err = 0
    for f in files:
        errors, warns = check_file(f, known)
        print(f"== {f.relative_to(ROOT)}: 오류 {len(errors)} · 경고 {len(warns)}")
        for e in errors:
            print("  ERROR", e)
        for w in warns:
            print("  WARN ", w)
        total_err += len(errors)
    sys.exit(1 if total_err else 0)


if __name__ == "__main__":
    main()
