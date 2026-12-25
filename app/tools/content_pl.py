#!/usr/bin/env python3
"""폴란드어유니버스 콘텐츠 생성기 — assets/data/ 의 회화·표현 포인트·단어·빈도 파일을 쓴다.

모든 문장·단어는 자체 제작(표준 폴란드어, 크라쿠프 배경). 출판물·자막 원문을 넣지 않는다.
  python3 tools/content_pl.py        # app 폴더에서 실행 → assets/data/** 덮어씀
칸 이름은 템플릿 그대로: 대상어 = `es`(회화) / `tx`(단어) / `tl`(표현 포인트), `rd` = 한글 독음, `ko` = 뜻.
회화는 공통 원칙(https://talkverse.uk/talkverse/dialogue-rules/)을 따른다:
  레벨 = 절벽 구간(R1 6~8턴), 모든 턴 한글 독음, 설명 한국어, 편마다 반전 1회(`twist`), 수위 12+(`flags`),
  편 메타 purpose[]·domain[]·region·scene·variant, 원어민 검수 전 `draft`.
폴란드어 특이점(독음 표기표·턴 길이·성별판)은 docs/DIALOGUE_PL.md.
"""
import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "assets/data"
VERSION = "v1-2026-11-02"
VARIANT = "pl_PL"  # 표준 폴란드어(바르샤바·크라쿠프 공통 구어)

CHARACTERS = {
    "A": {"name": "민수", "role": "한국인 학습자(남)", "gender": "male"},
    "B": {"name": "카시아", "role": "폴란드 현지인(여) · 언어교환 친구", "gender": "female"},
    "C": {"name": "현지인", "role": "가게·카페·식당 직원, 행인(장면마다 다름)", "gender": "any"},
}

# 편: (id, 제목, 이모지, 메타, 턴)   턴: (speaker, 폴란드어, 독음, 뜻, tags, flags)
#   tags: "twist"(반전 턴) · "gender_m"(학습자 성별 활용형 — §6 성별판 치환 대상)
EPISODES = [
    ("ep1", "첫 만남", "👋",
     {"level": "R1", "purpose": ["making_friends", "travel"], "domain": ["friends"], "region": "Kraków",
      "scene": "언어교환 카페 · 처음 만나는 자리", "register": "반말(친구)"},
     [
        ("B", "Cześć! Ty jesteś Minsu, prawda?", "체시치! 티 예스테시 민수, 프라브다?", "안녕! 네가 민수지, 맞지?", [], []),
        ("A", "Tak, to ja. Miło mi, Kasia.", "탁, 토 야. 미워 미, 카샤.", "응, 나야. 반가워, 카시아.", [], []),
        ("B", "Mnie też. Skąd jesteś?", "므니에 테시. 스콘트 예스테시?", "나도. 어디서 왔어?", [], []),
        ("A", "Jestem z Korei, z Seulu.", "예스템 스 코레이, 스 세울루.", "한국, 서울에서 왔어.", [], []),
        ("B", "Super! Mówisz dobrze po polsku.", "수페르! 무비시 도브제 포 폴스쿠.", "멋지다! 폴란드어 잘하네.", [], []),
        ("A", "Dziękuję, ale uczę się dopiero trzy miesiące.", "지엥쿠예, 알레 우체 시엥 도피에로 치 미에숑체.", "고마워, 근데 배운 지 겨우 석 달이야.", [], []),
        ("B", "Trzy miesiące? Myślałam, że trzy lata!", "치 미에숑체? 미실라완, 제 치 라타!", "석 달? 3년인 줄 알았어!", ["twist"], []),
        ("A", "No co ty! Ale dziękuję bardzo.", "노 초 티! 알레 지엥쿠예 바르조.", "에이, 뭘! 그래도 정말 고마워.", [], []),
     ]),
    ("ep2", "시장", "🍎",
     {"level": "R1", "purpose": ["travel"], "domain": ["life", "travel"], "region": "Kraków",
      "scene": "노천 시장 과일 가게 · 값 묻기", "register": "존댓말(거래)"},
     [
        ("A", "Dzień dobry. Ile kosztują te jabłka?", "지엔 도브리. 일레 코슈투용 테 야프카?", "안녕하세요. 이 사과 얼마예요?", [], []),
        ("C", "Cztery złote za kilo.", "치테리 즈워테 자 킬로.", "킬로에 4즈워티요.", [], []),
        ("A", "Poproszę dwa kilo.", "포프로셰 드바 킬로.", "2킬로 주세요.", [], []),
        ("C", "Proszę bardzo. Coś jeszcze?", "프로셰 바르조. 초시 예슈체?", "여기요. 더 필요하세요?", [], []),
        ("A", "Tak, jeszcze gruszki, pół kilo.", "탁, 예슈체 그루슈키, 푸우 킬로.", "네, 배도요, 반 킬로.", [], []),
        ("C", "Niestety, gruszki się skończyły.", "니에스테티, 그루슈키 시엥 스콘치위.", "아쉽게도 배는 다 팔렸어요.", ["twist"], []),
        ("A", "Szkoda. To tylko jabłka. Ile płacę?", "슈코다. 토 틸코 야프카. 일레 프와체?", "아쉽네요. 그럼 사과만요. 얼마 드려요?", [], []),
        ("C", "Osiem złotych. Dziękuję i do widzenia!", "오시엠 즈워티흐. 지엥쿠예 이 도 비제니아!", "8즈워티요. 감사합니다, 안녕히 가세요!", [], []),
     ]),
    ("ep3", "카페", "☕",
     {"level": "R1", "purpose": ["travel", "making_friends"], "domain": ["life"], "region": "Kraków",
      "scene": "카페 카운터 · 주문·계산", "register": "존댓말(거래)"},
     [
        ("C", "Dzień dobry, co podać?", "지엔 도브리, 초 포다치?", "안녕하세요, 뭐 드릴까요?", [], []),
        ("A", "Poproszę kawę z mlekiem.", "포프로셰 카베 즈 믈레키엠.", "우유 넣은 커피 주세요.", [], []),
        ("C", "Dużą czy małą?", "두종 치 마워?", "큰 거요, 작은 거요?", [], []),
        ("A", "Małą. I jeden sernik, proszę.", "마워. 이 예덴 세르닉, 프로셰.", "작은 거요. 그리고 세르닉 하나 주세요.", [], []),
        ("C", "Przepraszam, sernika już nie ma. Jest szarlotka.", "프셰프라샴, 세르니카 유시 니에 마. 예스트 샤를로트카.", "죄송해요, 세르닉은 다 떨어졌어요. 샤를로트카는 있어요.", ["twist"], []),
        ("A", "Dobrze, to szarlotkę. Na miejscu.", "도브제, 토 샤를로트케. 나 미에이스추.", "좋아요, 그럼 샤를로트카요. 여기서 먹을게요.", [], []),
        ("C", "Razem osiemnaście złotych. Kartą czy gotówką?", "라젬 오시엠나시치에 즈워티흐. 카르통 치 고투프콩?", "모두 18즈워티예요. 카드요, 현금이요?", [], []),
        ("A", "Kartą, proszę. Dziękuję bardzo.", "카르통, 프로셰. 지엥쿠예 바르조.", "카드요. 정말 감사합니다.", [], []),
     ]),
    ("ep4", "길 묻기", "🗺️",
     {"level": "R1", "purpose": ["travel"], "domain": ["travel", "life"], "region": "Kraków",
      "scene": "구시가 거리 · 행인에게 길 묻기", "register": "존댓말(낯선 사이, pan/pani)"},
     [
        ("A", "Przepraszam, gdzie jest Rynek Główny?", "프셰프라샴, 그제 예스트 리넥 그우브니?", "실례합니다, 중앙 광장이 어디예요?", [], []),
        ("C", "Prosto, a potem w lewo. To blisko.", "프로스토, 아 포템 브 레보. 토 블리스코.", "직진하다가 왼쪽이요. 가까워요.", [], []),
        ("A", "Ile minut pieszo?", "일레 미누트 피에쇼?", "걸어서 몇 분이에요?", [], []),
        ("C", "Jakieś dziesięć minut.", "야키에시 지에시엥치 미누트.", "한 10분쯤요.", [], []),
        ("A", "A tramwaj tam jedzie?", "아 트람바이 탐 예지에?", "트램도 거기 가요?", [], []),
        ("C", "Jedzie, ale... pan już jest na Rynku. To tutaj!", "예지에, 알레... 판 유시 예스트 나 린쿠. 토 투타이!", "가긴 가는데... 이미 중앙 광장에 계세요. 여기예요!", ["twist", "gender_m"], []),
        ("A", "Naprawdę? Bardzo dziękuję!", "나프라브데? 바르조 지엥쿠예!", "정말요? 정말 감사합니다!", [], []),
        ("C", "Nie ma za co. Miłego dnia!", "니에 마 자 초. 미웨고 드니아!", "별말씀을요. 좋은 하루 보내세요!", [], []),
     ]),
    ("ep5", "식당", "🥟",
     {"level": "R1", "purpose": ["travel"], "domain": ["life", "travel"], "region": "Kraków",
      "scene": "전통 식당 · 자리·주문", "register": "존댓말(거래)"},
     [
        ("C", "Dobry wieczór. Stolik dla dwóch osób?", "도브리 비에추르. 스톨릭 들라 드부흐 오숩?", "안녕하세요. 두 분 자리요?", [], []),
        ("A", "Nie, dla jednej osoby.", "니에, 들라 예드네이 오소비.", "아니요, 한 명이요.", [], []),
        ("C", "Proszę tutaj. Oto menu.", "프로셰 투타이. 오토 메뉴.", "이쪽으로요. 메뉴입니다.", [], []),
        ("A", "Poproszę pierogi z mięsem i wodę.", "포프로셰 피에로기 즈 미엥셈 이 보데.", "고기 피에로기랑 물 주세요.", [], []),
        ("C", "Gazowaną czy niegazowaną?", "가조바농 치 니에가조바농?", "탄산이요, 무탄산이요?", [], []),
        ("A", "Niegazowaną, proszę.", "니에가조바농, 프로셰.", "무탄산으로 주세요.", [], []),
        ("C", "Pierogi są bardzo dobre... bo robi je moja mama!", "피에로기 송 바르조 도브레... 보 로비 예 모야 마마!", "피에로기 아주 맛있어요... 저희 엄마가 만들거든요!", ["twist"], []),
        ("A", "Ha! To na pewno zamawiam.", "하! 토 나 페브노 자마비암.", "하! 그럼 무조건 주문할게요.", [], []),
     ]),
    ("ep6", "전화·약속", "📱",
     {"level": "R1", "purpose": ["making_friends", "media"], "domain": ["friends", "culture"], "region": "Kraków",
      "scene": "전화 · 주말 영화 약속", "register": "반말(친구)"},
     [
        ("A", "Cześć Kasia, masz czas w sobotę?", "체시치 카샤, 마슈 차스 프 소보테?", "카시아 안녕, 토요일에 시간 있어?", [], []),
        ("B", "Hej! W sobotę? Chyba tak. Co planujesz?", "헤이! 프 소보테? 히바 탁. 초 플라누예슈?", "안녕! 토요일? 아마 돼. 뭐 할 계획이야?", [], []),
        ("A", "Może kino? Jest nowy polski film.", "모제 키노? 예스트 노비 폴스키 필름.", "영화 어때? 새 폴란드 영화가 있어.", [], []),
        ("B", "Chętnie! O której?", "헹트니에! 오 크투레이?", "좋아! 몇 시에?", [], []),
        ("A", "O szóstej wieczorem.", "오 슈스테이 비에초렘.", "저녁 6시에.", [], []),
        ("B", "O szóstej... Ojej, o szóstej mam urodziny u babci!", "오 슈스테이... 오예이, 오 슈스테이 맘 우로지니 우 밥치!", "6시... 앗, 6시엔 할머니 생신 모임이 있어!", ["twist"], []),
        ("A", "Nie ma problemu. To może w niedzielę?", "니에 마 프로블레무. 토 모제 브 니에지엘레?", "문제없어. 그럼 일요일은 어때?", [], []),
        ("B", "W niedzielę jest idealnie. Do zobaczenia!", "브 니에지엘레 예스트 이데알니에. 도 조바체니아!", "일요일이면 딱 좋아. 그때 봐!", [], []),
     ]),
    ("ep7", "집 방문", "🏠",
     {"level": "R1", "purpose": ["making_friends", "love"], "domain": ["friends", "life"], "region": "Kraków",
      "scene": "카시아 집 · 차와 케이크", "register": "반말(친구)"},
     [
        ("B", "Wejdź, wejdź! Zdejmij buty, proszę.", "베이치, 베이치! 즈데이미 부티, 프로셰.", "들어와, 들어와! 신발은 벗어 줘.", [], []),
        ("A", "Jasne. Masz piękne mieszkanie.", "야스네. 마슈 피엥크네 미에슈카니에.", "그럼. 집 정말 예쁘다.", [], []),
        ("B", "Dziękuję. Chcesz herbatę czy kawę?", "지엥쿠예. 흐체슈 헤르바테 치 카베?", "고마워. 차 마실래, 커피 마실래?", [], []),
        ("A", "Herbatę poproszę. Przyniosłem ciasto.", "헤르바테 포프로셰. 프시니오스웸 치아스토.", "차 마실게. 케이크 가져왔어.", ["gender_m"], []),
        ("B", "O, jak miło! Jakie?", "오, 약 미워! 야키에?", "오, 고마워라! 무슨 케이크야?", [], []),
        ("A", "Sernik... z twojej ulubionej kawiarni.", "세르닉... 스 트보예이 울루비오네이 카비아르니.", "세르닉... 네가 제일 좋아하는 카페 거야.", ["twist"], []),
        ("B", "Pamiętałeś? Naprawdę pamiętałeś!", "파미엔타웨시? 나프라브데 파미엔타웨시!", "기억했어? 진짜 기억했구나!", ["gender_m"], []),
        ("A", "Oczywiście. Smacznego!", "오치비시치에. 스마츠네고!", "당연하지. 맛있게 먹어!", [], []),
     ]),
]

# 표현 포인트 — (id, key, label, 설명, [(폴란드어, 독음, 뜻)])
PATTERNS = [
    ("p01", "인사·소개", "회화1 · 첫 만남",
     "Cześć = 안녕(반말) · Dzień dobry = 안녕하세요(낮) · Dobry wieczór = 안녕하세요(저녁) / Jestem z + 소유격(z Korei) = ~에서 왔어요 / Miło mi = 반가워요 / Mówisz po polsku = 폴란드어를 해",
     [("Cześć! Miło mi.", "체시치! 미워 미.", "안녕! 반가워."), ("Jestem z Korei, z Seulu.", "예스템 스 코레이, 스 세울루.", "한국, 서울에서 왔어."),
      ("Skąd jesteś?", "스콘트 예스테시?", "어디서 왔어?"), ("Mówisz dobrze po polsku.", "무비시 도브제 포 폴스쿠.", "폴란드어 잘하네.")]),
    ("p02", "동사 być·시간 표현", "회화1 · 배운 기간",
     "być(이다·있다) 현재: jestem 나 · jesteś 너 · jest 그/그녀 / uczę się = 나는 배운다(재귀 się) / dopiero = 겨우·이제 막 / 기간: miesiąc 달 → trzy miesiące(2~4 는 복수형) / Myślałam(여)·Myślałem(남) = ~인 줄 알았어 — 과거형은 화자 성별에 따라 바뀐다",
     [("Uczę się dopiero trzy miesiące.", "우체 시엥 도피에로 치 미에숑체.", "배운 지 겨우 석 달이야."), ("Myślałam, że trzy lata!", "미실라완, 제 치 라타!", "3년인 줄 알았어!(여성 화자)"),
      ("No co ty!", "노 초 티!", "에이, 뭘!")]),
    ("p03", "값 묻기·수량", "회화2 · 시장",
     "Ile kosztuje(단수)/kosztują(복수) = 얼마예요? / Poproszę + 대격 = ~주세요 / za kilo = 킬로당 / pół kilo = 반 킬로 / 숫자+złote(2~4)·złotych(5~) / Coś jeszcze? = 더 필요하세요? / Niestety = 아쉽게도 / Szkoda = 아쉽네요",
     [("Ile kosztują te jabłka?", "일레 코슈투용 테 야프카?", "이 사과 얼마예요?"), ("Poproszę dwa kilo.", "포프로셰 드바 킬로.", "2킬로 주세요."),
      ("Niestety, gruszki się skończyły.", "니에스테티, 그루슈키 시엥 스콘치위.", "아쉽게도 배는 다 팔렸어요."), ("Ile płacę?", "일레 프와체?", "얼마 드려요?")]),
    ("p04", "주문·계산", "회화3 · 카페",
     "Co podać? = 뭐 드릴까요? / Poproszę kawę z mlekiem — 주문은 명사 대격(kawa→kawę, herbata→herbatę) / Dużą czy małą? = 큰 거, 작은 거?(czy = 또는) / już nie ma = 이제 없다 / Na miejscu = 매장에서 · Na wynos = 포장 / Kartą czy gotówką? = 카드, 현금?(조격)",
     [("Poproszę kawę z mlekiem.", "포프로셰 카베 즈 믈레키엠.", "우유 넣은 커피 주세요."), ("Sernika już nie ma.", "세르니카 유시 니에 마.", "세르닉은 다 떨어졌어요."),
      ("Na miejscu.", "나 미에이스추.", "여기서 먹을게요."), ("Kartą, proszę.", "카르통, 프로셰.", "카드로요.")]),
    ("p05", "길 묻기·방향", "회화4 · 길 묻기",
     "Przepraszam, gdzie jest ~? = 실례합니다, ~가 어디예요? / prosto 직진 · w lewo 왼쪽 · w prawo 오른쪽 / blisko 가깝다 · daleko 멀다 / pieszo = 걸어서 / Jakieś dziesięć minut = 한 10분쯤 / pan(남)·pani(여) = 낯선 어른에게 '당신' 대신 쓰는 존칭 / Nie ma za co = 별말씀을요",
     [("Gdzie jest Rynek Główny?", "그제 예스트 리넥 그우브니?", "중앙 광장이 어디예요?"), ("Prosto, a potem w lewo.", "프로스토, 아 포템 브 레보.", "직진하다가 왼쪽이요."),
      ("Ile minut pieszo?", "일레 미누트 피에쇼?", "걸어서 몇 분이에요?"), ("Nie ma za co.", "니에 마 자 초.", "별말씀을요.")]),
    ("p06", "식당·수 일치", "회화5 · 식당",
     "Stolik dla + 소유격 = ~명 자리(dla dwóch osób / dla jednej osoby) / pierogi z mięsem = 고기 피에로기(z + 조격) / woda gazowana 탄산수 · niegazowana 무탄산 — 주문할 땐 대격 -ą / są = (복수) ~이다 / na pewno = 꼭·분명히",
     [("Stolik dla dwóch osób?", "스톨릭 들라 드부흐 오숩?", "두 분 자리요?"), ("Poproszę pierogi z mięsem.", "포프로셰 피에로기 즈 미엥셈.", "고기 피에로기 주세요."),
      ("Niegazowaną, proszę.", "니에가조바농, 프로셰.", "무탄산으로 주세요."), ("To na pewno zamawiam.", "토 나 페브노 자마비암.", "그럼 꼭 주문할게요.")]),
    ("p07", "약속·요일·시간", "회화6 · 전화·약속",
     "Masz czas w sobotę? = 토요일에 시간 있어?(w + 대격: w sobotę · w niedzielę) / O której? = 몇 시에? → o szóstej(6시에, 서수 처격) / Może ~? = ~어때? / Chętnie = 기꺼이·좋아 / mam urodziny = 생일이야 / u babci = 할머니 댁에서 / Do zobaczenia = 또 봐",
     [("Masz czas w sobotę?", "마슈 차스 프 소보테?", "토요일에 시간 있어?"), ("O której? — O szóstej wieczorem.", "오 크투레이? — 오 슈스테이 비에초렘.", "몇 시에? — 저녁 6시에."),
      ("To może w niedzielę?", "토 모제 브 니에지엘레?", "그럼 일요일은 어때?"), ("Do zobaczenia!", "도 조바체니아!", "또 봐!")]),
    ("p08", "방문·과거형 성별", "회화7 · 집 방문",
     "Wejdź = 들어와(명령) · Zdejmij buty = 신발 벗어 / Chcesz A czy B? = A 할래, B 할래? / 과거형 어미는 화자 성별: Przyniosłem(남)·Przyniosłam(여) 가져왔어, Pamiętałeś(남에게)·Pamiętałaś(여에게) 기억했어? / twój·twoja ulubiony = 네가 제일 좋아하는 / Smacznego! = 맛있게 먹어",
     [("Wejdź! Zdejmij buty, proszę.", "베이치! 즈데이미 부티, 프로셰.", "들어와! 신발은 벗어 줘."), ("Przyniosłem ciasto.", "프시니오스웸 치아스토.", "케이크 가져왔어.(남성 화자)"),
      ("Pamiętałeś?", "파미엔타웨시?", "기억했어?(남성에게)"), ("Smacznego!", "스마츠네고!", "맛있게 먹어!")]),
]

# 주제별 단어 — (주제 id, 제목, 이모지, [(폴란드어, 독음, 뜻)])
THEMES = [
    ("greet", "인사·기본", "👋", [
        ("Cześć", "체시치", "안녕(반말, 만날 때·헤어질 때)"), ("Dzień dobry", "지엔 도브리", "안녕하세요(낮)"), ("Dobry wieczór", "도브리 비에추르", "안녕하세요(저녁)"),
        ("Do widzenia", "도 비제니아", "안녕히 가세요"), ("Dziękuję", "지엥쿠예", "감사합니다"), ("Proszę", "프로셰", "주세요 / 여기요 / 천만에요"),
        ("Przepraszam", "프셰프라샴", "실례합니다 / 죄송합니다"), ("Tak", "탁", "네"), ("Nie", "니에", "아니요"), ("Dobrze", "도브제", "좋아요 / 알겠어요"),
        ("Miło mi", "미워 미", "반가워요"), ("Nie ma za co", "니에 마 자 초", "별말씀을요"), ("Jasne", "야스네", "그럼 / 물론"), ("Na zdrowie", "나 즈드로비에", "건배 / (재채기) 건강하세요"),
    ]),
    ("num", "숫자", "🔢", [
        ("jeden", "예덴", "1"), ("dwa", "드바", "2"), ("trzy", "치", "3"), ("cztery", "치테리", "4"), ("pięć", "피엥치", "5"),
        ("sześć", "셰시치", "6"), ("siedem", "시에뎀", "7"), ("osiem", "오시엠", "8"), ("dziewięć", "지에비엥치", "9"), ("dziesięć", "지에시엥치", "10"),
        ("dwadzieścia", "드바지에시치아", "20"), ("sto", "스토", "100"), ("tysiąc", "티숑츠", "1,000"), ("złoty", "즈워티", "즈워티(화폐)"), ("grosz", "그로슈", "그로시(1/100 즈워티)"),
    ]),
    ("food", "음식·음료", "🥟", [
        ("pierogi", "피에로기", "피에로기(만두)"), ("zupa", "주파", "수프"), ("żurek", "주렉", "주렉(호밀 발효 수프)"), ("bigos", "비고스", "비고스(양배추 찜)"),
        ("chleb", "흘렙", "빵"), ("ser", "세르", "치즈"), ("mięso", "미엥소", "고기"), ("kurczak", "쿠르착", "닭고기"), ("ryba", "리바", "생선"),
        ("ziemniaki", "지엠니아키", "감자"), ("jabłko", "야프코", "사과"), ("woda", "보다", "물"), ("kawa", "카바", "커피"), ("herbata", "헤르바타", "차"),
        ("sernik", "세르닉", "세르닉(치즈케이크)"), ("szarlotka", "샤를로트카", "샤를로트카(사과 파이)"), ("smaczny", "스마츠니", "맛있는"), ("Smacznego!", "스마츠네고", "맛있게 드세요!"),
    ]),
    ("move", "교통·이동", "🚋", [
        ("tramwaj", "트람바이", "트램"), ("autobus", "아우토부스", "버스"), ("pociąg", "포치옹크", "기차"), ("taksówka", "탁수프카", "택시"),
        ("lotnisko", "로트니스코", "공항"), ("dworzec", "드보젝", "역(터미널)"), ("przystanek", "프시스타넥", "정류장"), ("bilet", "빌렛", "표"),
        ("prosto", "프로스토", "직진"), ("w lewo", "브 레보", "왼쪽으로"), ("w prawo", "프 프라보", "오른쪽으로"), ("blisko", "블리스코", "가까이"), ("daleko", "달레코", "멀리"),
        ("pieszo", "피에쇼", "걸어서"), ("Gdzie jest ~?", "그제 예스트", "~가 어디예요?"),
    ]),
    ("place", "장소", "📍", [
        ("rynek", "리넥", "광장·시장"), ("sklep", "스클렙", "가게"), ("restauracja", "레스타우라치아", "식당"), ("kawiarnia", "카비아르니아", "카페"),
        ("hotel", "호텔", "호텔"), ("kościół", "코시치우", "교회·성당"), ("szpital", "슈피탈", "병원"), ("bank", "방크", "은행"), ("apteka", "압테카", "약국"),
        ("dom", "돔", "집"), ("mieszkanie", "미에슈카니에", "아파트(주거)"), ("szkoła", "슈코와", "학교"), ("biuro", "비우로", "사무실"), ("toaleta", "토알레타", "화장실"),
        ("tutaj", "투타이", "여기"), ("tam", "탐", "저기"),
    ]),
    ("time", "시간·요일", "⏰", [
        ("rano", "라노", "아침에"), ("południe", "포우드니에", "정오"), ("wieczorem", "비에초렘", "저녁에"), ("noc", "노츠", "밤"),
        ("dzisiaj", "지시아이", "오늘"), ("jutro", "유트로", "내일"), ("wczoraj", "프초라이", "어제"), ("teraz", "테라스", "지금"),
        ("godzina", "고지나", "시·시간"), ("minuta", "미누타", "분"), ("tydzień", "티지엔", "주"), ("miesiąc", "미에숑츠", "달·월"), ("rok", "록", "년"),
        ("poniedziałek", "포니에지아웩", "월요일"), ("sobota", "소보타", "토요일"), ("niedziela", "니에지엘라", "일요일"), ("O której?", "오 크투레이", "몇 시에?"),
    ]),
    ("shop", "쇼핑·계산", "🛍️", [
        ("Ile kosztuje?", "일레 코슈투예", "얼마예요?"), ("drogi", "드로기", "비싼"), ("tani", "타니", "싼"), ("Poproszę ~", "포프로셰", "~주세요"),
        ("pieniądze", "피에니온제", "돈"), ("karta", "카르타", "카드"), ("gotówka", "고투프카", "현금"), ("reszta", "레슈타", "거스름돈"),
        ("paragon", "파라곤", "영수증"), ("torba", "토르바", "가방·봉투"), ("kilo", "킬로", "킬로"), ("Coś jeszcze?", "초시 예슈체", "더 필요하세요?"), ("To wszystko", "토 프시스트코", "그게 다예요"),
    ]),
    ("people", "사람·가족", "👨‍👩‍👧", [
        ("mama", "마마", "엄마"), ("tata", "타타", "아빠"), ("brat", "브라트", "형·오빠·남동생"), ("siostra", "시오스트라", "누나·언니·여동생"),
        ("babcia", "밥치아", "할머니"), ("dziadek", "지아덱", "할아버지"), ("przyjaciel", "프시야치엘", "친구(남)"), ("przyjaciółka", "프시야치우카", "친구(여)"),
        ("kolega", "콜레가", "동료·친구(남)"), ("koleżanka", "콜레잔카", "동료·친구(여)"), ("pan", "판", "~씨·선생님(남성 존칭)"), ("pani", "파니", "~씨·선생님(여성 존칭)"),
        ("dziecko", "지에츠코", "아이"), ("człowiek", "츠워비엑", "사람"),
    ]),
]

# 고빈도 단어 — (단어, 품사, 뜻). 순위는 구어 기능어 → 기본 동사·명사 순으로 자체 정리(통계 코퍼스 비공개).
FREQ = [
    ("nie", "part", "아니요 / 부정(~않다)"), ("to", "pron", "이것 / ~이다(연결)"), ("i", "conj", "그리고"), ("w", "prep", "~에·~안에(+처격/대격)"),
    ("na", "prep", "~위에·~로(+처격/대격)"), ("z", "prep", "~와·~에서(+조격/소유격)"), ("się", "part", "재귀 조사"), ("jest", "v", "~이다(3인칭 단수)"),
    ("tak", "part", "네 / 그렇게"), ("co", "pron", "무엇"), ("ja", "pron", "나"), ("ty", "pron", "너"), ("on", "pron", "그"), ("ona", "pron", "그녀"),
    ("my", "pron", "우리"), ("wy", "pron", "너희"), ("oni", "pron", "그들"), ("ten", "det", "이(남성)"), ("ta", "det", "이(여성)"), ("te", "det", "이(복수)"),
    ("a", "conj", "그런데·그리고(대조)"), ("ale", "conj", "하지만"), ("czy", "part", "~입니까?(의문) / 또는"), ("że", "conj", "~라고(종속)"), ("bo", "conj", "왜냐하면"),
    ("do", "prep", "~로·~까지(+소유격)"), ("o", "prep", "~에 대해 / ~시에"), ("u", "prep", "~네 집에서(+소유격)"), ("dla", "prep", "~를 위해(+소유격)"), ("za", "prep", "~당·~뒤에"),
    ("gdzie", "adv", "어디"), ("kiedy", "adv", "언제"), ("jak", "adv", "어떻게 / ~처럼"), ("ile", "pron", "얼마나"), ("kto", "pron", "누구"), ("dlaczego", "adv", "왜"),
    ("jestem", "v", "나는 ~이다"), ("jesteś", "v", "너는 ~이다"), ("są", "v", "~이다(3인칭 복수)"), ("mam", "v", "나는 가지고 있다"), ("masz", "v", "너는 가지고 있다"), ("ma", "v", "가지고 있다(3인칭)"),
    ("być", "v", "~이다·있다"), ("mieć", "v", "가지다"), ("chcieć", "v", "원하다"), ("móc", "v", "~할 수 있다"), ("musieć", "v", "~해야 하다"), ("wiedzieć", "v", "알다(사실)"),
    ("znać", "v", "알다(사람·장소)"), ("mówić", "v", "말하다"), ("iść", "v", "가다(걸어서)"), ("jechać", "v", "가다(타고)"), ("robić", "v", "하다·만들다"), ("jeść", "v", "먹다"),
    ("pić", "v", "마시다"), ("kupić", "v", "사다"), ("płacić", "v", "지불하다"), ("lubić", "v", "좋아하다"), ("kochać", "v", "사랑하다"), ("mieszkać", "v", "살다(거주)"),
    ("pracować", "v", "일하다"), ("uczyć się", "v", "배우다"), ("rozumieć", "v", "이해하다"), ("widzieć", "v", "보다"), ("czekać", "v", "기다리다"), ("pamiętać", "v", "기억하다"),
    ("proszę", "v", "주세요 / 여기요"), ("dziękuję", "v", "감사합니다"), ("przepraszam", "v", "죄송합니다 / 실례합니다"), ("poproszę", "v", "~주세요(주문)"),
    ("dobry", "adj", "좋은"), ("zły", "adj", "나쁜 / 화난"), ("duży", "adj", "큰"), ("mały", "adj", "작은"), ("nowy", "adj", "새로운"), ("stary", "adj", "오래된·늙은"),
    ("piękny", "adj", "아름다운"), ("drogi", "adj", "비싼·소중한"), ("tani", "adj", "싼"), ("polski", "adj", "폴란드의"), ("koreański", "adj", "한국의"), ("ulubiony", "adj", "가장 좋아하는"),
    ("bardzo", "adv", "매우"), ("dobrze", "adv", "잘·좋아요"), ("też", "adv", "~도"), ("tylko", "adv", "~만"), ("już", "adv", "이미·벌써"), ("jeszcze", "adv", "아직·더"),
    ("teraz", "adv", "지금"), ("dzisiaj", "adv", "오늘"), ("jutro", "adv", "내일"), ("może", "adv", "아마 / ~어때?"), ("naprawdę", "adv", "정말"), ("na pewno", "adv", "꼭·분명히"),
    ("tutaj", "adv", "여기"), ("tam", "adv", "저기"), ("prosto", "adv", "곧장"), ("blisko", "adv", "가까이"), ("daleko", "adv", "멀리"), ("razem", "adv", "함께·합계"),
    ("czas", "n", "시간"), ("dzień", "n", "날·낮"), ("godzina", "n", "시 / 시간(60분)"), ("dom", "n", "집"), ("praca", "n", "일"), ("szkoła", "n", "학교"),
    ("człowiek", "n", "사람"), ("przyjaciel", "n", "친구"), ("rodzina", "n", "가족"), ("mama", "n", "엄마"), ("woda", "n", "물"), ("kawa", "n", "커피"),
    ("jedzenie", "n", "음식"), ("pieniądze", "n", "돈"), ("miasto", "n", "도시"), ("ulica", "n", "거리"), ("sklep", "n", "가게"), ("film", "n", "영화"),
    ("jeden", "num", "1"), ("dwa", "num", "2"), ("trzy", "num", "3"), ("cztery", "num", "4"), ("pięć", "num", "5"), ("dziesięć", "num", "10"), ("sto", "num", "100"),
    ("cześć", "intj", "안녕(반말)"), ("dzień dobry", "intj", "안녕하세요"), ("do widzenia", "intj", "안녕히 가세요"), ("ojej", "intj", "앗·어머"), ("super", "intj", "멋지다"),
]


def write_json(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(obj, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def main():
    episodes = []
    for eid, title, emoji, meta, turns in EPISODES:
        episodes.append({
            "id": eid, "title": title, "emoji": emoji, "scenario": f"회화 · {title} — {meta['scene']}",
            "level": meta["level"], "purpose": meta["purpose"], "domain": meta["domain"],
            "region": meta["region"], "scene": meta["scene"], "variant": VARIANT, "register": meta["register"],
            "status": "draft",  # 원어민 검수 전
            "turns": [{"num": i + 1, "speaker": sp, "es": pl, "rd": rd, "ko": ko, "note": None,
                       "tags": tags, "twist": "twist" in tags, "flags": flags}
                      for i, (sp, pl, rd, ko, tags, flags) in enumerate(turns)],
        })
    total = sum(len(e["turns"]) for e in episodes)
    write_json(DATA / "dialogues/L1.json", {
        "level": "L1", "variety": VARIANT, "version": VERSION, "schema": "v3-R1-dialogue-rules",
        "cliff_level": "R1",
        "title": "R1 — 폴란드어 회화",
        "description": "표준 폴란드어 생활 회화(크라쿠프) — 첫 만남·시장·카페·길 묻기·식당·약속·집 방문. 폴란드어 · 한글 독음 · 뜻.",
        "rules": "https://talkverse.uk/talkverse/dialogue-rules/",
        "kpi": {"episodes_target": len(episodes), "turns_per_episode": "6~8 (R1)", "turns_total_target": total,
                "turns_total_current": total, "progress_pct": 100.0},
        "characters": CHARACTERS, "function_words": [], "episodes": episodes,
    })
    write_json(DATA / "dialogues/_meta.json", {
        "lang": "pl", "variety": VARIANT, "label": "표준 폴란드어 (크라쿠프 배경)", "version": VERSION, "schema": "v1",
        "rules": "https://talkverse.uk/talkverse/dialogue-rules/",
        "levels": {
            "L1": {"file": "L1.json", "cliff_level": "R1", "schema": "v3-R1-dialogue-rules", "target_turns": total, "current_turns": total, "status": "draft(원어민 검수 전)"},
            "L2": {"file": None, "cliff_level": "R2", "schema": "TBD", "target_turns": 300, "status": "미착수"},
            "L3": {"file": None, "cliff_level": "R3", "schema": "TBD", "target_turns": 300, "status": "미착수"},
        },
        "characters_canonical": CHARACTERS,
        "gender_variant": "학습자 성별판은 tags `gender_m` 턴만 규칙 치환(과거형 -łem/-łam, -łeś/-łaś, pan/pani) — docs/DIALOGUE_PL.md",
    })
    write_json(DATA / "grammar/lesson1.json", {
        "lesson": 1, "title": "회화 속 표현 포인트", "subtitle": "폴란드어 회화 문장에서 뽑은 표현·문법 노트", "tts_lang": "pl-PL",
        "stages": [{"stage": 1, "title": "장면별 표현"}],
        "patterns": [{"id": pid, "key": key, "label": label, "explanation": expl, "stage": 1,
                      "examples": [{"tl": tl, "rd": rd, "ko": ko} for tl, rd, ko in exs]}
                     for pid, key, label, expl, exs in PATTERNS],
    })
    write_json(DATA / "vocab/travel_expressions.json", {
        "_meta": "폴란드어 회화 표현",
        "themes": [{"id": f"회화_{e['title']}", "title": f"회화 · {e['title']}", "emoji": e["emoji"],
                    "sections": [{"title": e["title"],
                                  "words": [{"ko": t["ko"], "tx": t["es"], "rd": t["rd"], "ic": ""} for t in e["turns"]]}]}
                   for e in episodes],
    })
    write_json(DATA / "vocab/travel_words.json", {
        "_meta": "여행 폴란드어 주제별 단어",
        "themes": [{"id": tid, "title": title, "emoji": emoji,
                    "sections": [{"title": title, "words": [{"ko": ko, "tx": tx, "rd": rd, "ic": ""} for tx, rd, ko in words]}]}
                   for tid, title, emoji, words in THEMES],
    })
    with (DATA / "freq/lang_es_top.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(["rank", "word", "pos", "gender", "ko", "freq", "cum_pct", "region", "cefr"])
        for i, (word, pos, ko) in enumerate(FREQ, 1):
            w.writerow([i, word, pos, "", ko, "", "", "Top500", "A1"])
    write_json(DATA / "audio_manifest.json", {"words": {}})
    print(f"회화 {len(episodes)}편 {total}턴 · 표현 포인트 {len(PATTERNS)} · 단어 {sum(len(t[3]) for t in THEMES)} · 빈도 {len(FREQ)}")


if __name__ == "__main__":
    main()
