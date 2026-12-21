"""받아쓰기 숫자 → 읽기 후보(12-21 문법 세션, id cefa0c9 qa.py 숫자 맞춤과 같은 방식). qa.py 가 받아쓰기의 숫자 덩어리를 읽기로 바꾼 판들 중 가장 가까운 것으로 견준다(주격만 — 격 변화는 비슷함 점수로 흡수)."""
import itertools, re
O = 'zero jeden dwa trzy cztery pięć sześć siedem osiem dziewięć dziesięć jedenaście dwanaście trzynaście czternaście piętnaście szesnaście siedemnaście osiemnaście dziewiętnaście'.split()
T = '  dwadzieścia trzydzieści czterdzieści pięćdziesiąt sześćdziesiąt siedemdziesiąt osiemdziesiąt dziewięćdziesiąt'.split(' ')
H = ' sto dwieście trzysta czterysta pięćset sześćset siedemset osiemset dziewięćset'.split(' ')
U = [O[n] if n < 20 else (T[n // 10] + ' ' + (O[n % 10] if n % 10 else '')).strip() for n in range(100)]


def _k(k):
    if k == 1:
        return 'tysiąc'
    return say(k) + (' tysiące' if k % 10 in (2, 3, 4) and k % 100 not in (12, 13, 14) else ' tysięcy')


def say(n):
    if n < 100:
        return U[n]
    out = []
    if n >= 1000:
        out.append(_k(n // 1000)); n %= 1000
    if n >= 100:
        out.append(H[n // 100]); n %= 100
    if n:
        out.append(U[n])
    return ' '.join(out)


def reads(s):
    c = {' '.join(U[int(x)] for x in s)}
    if len(s) <= 8:
        c.add(say(int(s)))
        if len(s) in (3, 4):
            c.add(say(int(s[:-2])) + ' ' + say(int(s[-2:])))
        if len(s) == 3:
            c.add(say(int(s[0])) + ' ' + say(int(s[1:])))   # 7:30 → 730 → सात तीस
    return sorted(c)


def variants(raw):
    t = re.sub(r'(?<=\d)[.,:](?=\d)', '', raw)
    parts = re.split(r'(\d+)', t)
    nums = [i for i, x in enumerate(parts) if x.isdigit()]
    if not nums or len(nums) > 4:
        return [raw]
    out = []
    for combo in itertools.product(*[reads(parts[i]) for i in nums]):
        q = list(parts)
        for i, r in zip(nums, combo):
            q[i] = ' ' + r + ' '
        out.append(''.join(q))
    return out[:256] + [raw]
