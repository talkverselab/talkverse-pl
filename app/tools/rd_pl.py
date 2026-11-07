#!/usr/bin/env python3
"""폴란드어 → 한글 독음(docs/DIALOGUE_PL.md 표기표). to_rd("Cześć!") = "체시치!". 틀린 턴은 rd_manual: true + 손 독음."""
import re

V = "aeiouyąę"
# 내부 음소: x=ch, C=cz, S=sz, Z=ż·rz, Q=ś, G=ź, K=ć, D=dz, J=dź·dż, L=ł, N=ń, v=w, c=c, j=j
ONSET = {"p": "ㅍ", "b": "ㅂ", "t": "ㅌ", "d": "ㄷ", "k": "ㅋ", "g": "ㄱ", "f": "ㅍ", "v": "ㅂ", "s": "ㅅ", "z": "ㅈ",
         "S": "ㅅ", "Z": "ㅈ", "Q": "ㅅ", "G": "ㅈ", "C": "ㅊ", "c": "ㅊ", "K": "ㅊ", "D": "ㅈ", "J": "ㅈ", "x": "ㅎ", "h": "ㅎ",
         "m": "ㅁ", "n": "ㄴ", "N": "ㄴ", "l": "ㄹ", "r": "ㄹ", "": "ㅇ"}
CHO = "ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ"
JUNG = "ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ"
JONG = ["", "ㄱ", "ㄲ", "ㄳ", "ㄴ", "ㄵ", "ㄶ", "ㄷ", "ㄹ", "ㄺ", "ㄻ", "ㄼ", "ㄽ", "ㄾ", "ㄿ", "ㅀ", "ㅁ", "ㅂ", "ㅄ", "ㅅ", "ㅆ", "ㅇ"]
VOW = {"a": "ㅏ", "e": "ㅔ", "i": "ㅣ", "o": "ㅗ", "u": "ㅜ", "y": "ㅣ"}
PAL = {"a": "ㅑ", "e": "ㅖ", "o": "ㅛ", "u": "ㅠ", "i": "ㅣ", "y": "ㅣ"}  # j·ś 뒤
WV = {"a": "ㅘ", "e": "ㅞ", "o": "ㅝ", "u": "ㅜ", "i": "ㅟ", "y": "ㅟ"}   # ł 뒤
VOICED = {"b": "p", "d": "t", "g": "k", "v": "f", "z": "s", "Z": "S", "G": "Q", "D": "c", "J": "K"}
VOICELESS = set("ptkfscxSQCK")
SOFT = {"s": "Q", "z": "G", "c": "K", "n": "N"}


def syl(cho, jung, jong=""):
    return chr(0xAC00 + CHO.index(cho) * 588 + JUNG.index(jung) * 28 + JONG.index(jong))


def phones(w):
    w = w.lower()
    for a, b in (("dzi", "Ji"), ("dź", "J"), ("dż", "J"), ("dz", "D"), ("ch", "x"), ("cz", "C"), ("sz", "S"), ("ż", "Z"),
                 ("ś", "Q"), ("ź", "G"), ("ć", "K"), ("ń", "N"), ("ł", "L"), ("ó", "u"), ("w", "v")):
        w = w.replace(a, b)
    w = re.sub(r"(?<=[ptkx])rz", "S", w)
    w = w.replace("rz", "Z")
    # 연음화 i: si·zi·ci·ni + 모음 → ś·ź·ć·ń + 모음, 자음 앞·끝의 i 는 그대로 모음
    w = re.sub(r"([szcn])i(?=[aeouąę])", lambda m: SOFT[m.group(1)] + "'", w)
    w = re.sub(r"J" + "i(?=[aeouąę])", "J'", w)
    w = re.sub(r"([szcn])i", lambda m: SOFT[m.group(1)] + "i", w)
    return w


def devoice(p):
    p = list(p)
    # 뒤에서 앞으로: 어말·무성음 앞 유성 장애음 → 무성
    i = len(p) - 1
    while i >= 0:
        if p[i] in VOICED:
            nxt = next((c for c in p[i + 1:] if c != "'"), None)
            if nxt is None or nxt in VOICELESS:
                p[i] = VOICED[p[i]]
        i -= 1
    # 무성음 뒤 w → f, rz 는 phones 에서 처리
    for i in range(1, len(p)):
        if p[i] == "v" and p[i - 1] in VOICELESS:
            p[i] = "f"
    return "".join(p)


def hangul(p):
    """음소열 → 한글. 음절을 하나씩 끊는다."""
    out, i, n = [], 0, len(p)

    def is_v(c):
        return c in V

    while i < n:
        c = p[i]
        soft = i + 1 < n and p[i + 1] == "'"
        j = i + (2 if soft else 1)
        if is_v(c):  # 첫소리 없는 모음
            cons, vow, nxt = "", c, i + 1
        elif j < n and is_v(p[j]):
            cons, vow, nxt = c, p[j], j + 1
        else:  # 뒤에 모음 없는 자음
            if c == "r" and j < n and p[j] == "l":
                out.append("르")
                out[-1] = "ㄹ"  # 샤를로트카: 앞 음절 ㄹ받침 + 뒤 '르'
                out.append("르")
                out.pop()
            elif j < n and p[j] == "l" and c in "bpdtgkfvsz" and j + 1 < n and is_v(p[j + 1]):
                out.append(syl(ONSET[c], "ㅡ", "ㄹ"))  # 블리스코·들라
            else:
                out.append(lone(c, i == n - 1, soft))
            i = j
            continue
        nasal = {"ą": ("o", "ㅇ"), "ę": ("e", "ㅇ")}.get(vow)
        base = nasal[0] if nasal else vow
        jong = ""
        if nasal:
            at_end = nxt >= n
            jong = "ㅁ" if nxt < n and p[nxt] in "pb" else "ㅇ"
            if vow == "ę" and at_end:
                jong = ""
        elif nxt < n and not is_v(p[nxt]) and p[nxt] in "mnNlj" and (nxt + 1 >= n or not is_v(p[nxt + 1])) and not (nxt + 1 < n and p[nxt + 1] == "'"):
            q = p[nxt]
            if q == "j":
                jong = "@"
            else:
                jong = {"m": "ㅁ", "n": "ㄴ", "N": "ㄴ", "l": "ㄹ"}[q]
            nxt += 1
        elif nxt == n - 1 and p[nxt] in "kp":  # 어말 k·p 받침
            jong = {"k": "ㄱ", "p": "ㅂ"}[p[nxt]]
            nxt += 1
        elif nxt + 1 < n and p[nxt] == "l" and is_v(p[nxt + 1]):  # 모음 사이 l = ㄹㄹ
            jong = "ㄹ"
        if soft or cons in ("Q", "G", "K", "J", "N") and base != "i":
            out.append(syl(ONSET[cons], "ㅣ"))
            out.append(syl("ㅇ", VOW[base], "" if jong == "@" else jong))
        elif cons == "j":
            out.append(syl("ㅇ", PAL[base], "" if jong == "@" else jong))
        elif cons == "L":
            out.append(syl("ㅇ", WV[base], "" if jong == "@" else jong))
        elif cons == "S":
            out.append(syl("ㅅ", PAL[base], "" if jong == "@" else jong))
        else:
            out.append(syl(ONSET[cons], VOW[base], "" if jong == "@" else jong))
        if jong == "@" and base != "i":
            out.append("이")
        i = nxt
    return "".join(out)


def lone(c, final, soft=False):
    if c == "L":
        return "우"
    if c == "j":
        return "이"
    if c == "S":
        return "슈"
    if c in "QGZ":
        return "시" if final or c == "Q" else "즈"
    if c in "CKJ":
        return "치" if c != "J" else "지"
    if c in "cD":
        return "츠" if c == "c" else "즈"
    if c == "N":
        return "니" if not final else "ㄴ"
    if c == "m":
        return "ㅁ"
    if c == "n":
        return "ㄴ"
    if c == "l":
        return "ㄹ"
    return syl(ONSET[c], "ㅡ")


def fold(s):
    """낱자 받침(ㄴ·ㅁ·ㄹ)을 앞 글자에 붙인다."""
    out = ""
    for ch in s:
        if ch in "ㄴㅁㄹ" and out and "가" <= out[-1] <= "힣" and (ord(out[-1]) - 0xAC00) % 28 == 0:
            out = out[:-1] + chr(ord(out[-1]) + JONG.index(ch))
        elif ch in "ㄴㅁ":
            out += {"ㄴ": "느", "ㅁ": "므"}[ch]
        elif ch == "ㄹ":
            out += "르"
        else:
            out += ch
    return out


EXC = {"się": "시엥", "trzy": "치", "kasia": "카샤", "kasię": "카셰", "kasi": "카시", "kuba": "쿠바", "pan": "판", "tak": "탁",
       "są": "송", "jak": "약", "już": "유시", "film": "필름", "zdjęcie": "즈디엥치에", "zdjęć": "즈디엥치", "trzydzieści": "치지에시치", "menu": "메뉴", "wszystko": "프시스트코", "cześć": "체시치", "dziękuję": "지엥쿠예", "dzięki": "지엥키",
       "przepraszam": "프셰프라샴", "proszę": "프로셰", "spoko": "스포코"}
PREP = {"w", "z"}


def word(w):
    k = w.lower()
    if k in EXC:
        return EXC[k]
    return fold(hangul(devoice(phones(w))))


TOKEN = re.compile(r"\{\w+\}|[A-Za-zĄąĆćĘęŁłŃńÓóŚśŹźŻż]+|[^A-Za-zĄąĆćĘęŁłŃńÓóŚśŹźŻż{]+")


def to_rd(text):
    toks = TOKEN.findall(text)
    out = []
    i = 0
    while i < len(toks):
        t = toks[i]
        if t.lower() in PREP and i + 2 < len(toks) and toks[i + 1] == " " and toks[i + 2][0].isalpha():
            nxt = phones(toks[i + 2])[0]
            voiceless = nxt in VOICELESS
            if t.lower() == "w":
                out.append("프" if voiceless else "브")
            else:
                out.append("스" if voiceless else "즈")
            i += 1
            continue
        if t[0] == "{" or not t[0].isalpha():
            out.append(t)
        else:
            out.append(word(t))
        i += 1
    return re.sub(r"[^가-힣\s…,.?!\-{}\w]", "", "".join(out)).replace('"', "")


if __name__ == "__main__":
    import json, sys
    d = json.load(open("assets/data/dialogues/L1.json", encoding="utf-8"))
    same = tot = 0
    for e in d["episodes"]:
        for t in e["turns"]:
            r = to_rd(t["es"])
            tot += 1
            if r == t["rd"]:
                same += 1
            elif "-v" in sys.argv:
                print(t["es"], "\n  old", t["rd"], "\n  new", r)
    print(same, "/", tot)
