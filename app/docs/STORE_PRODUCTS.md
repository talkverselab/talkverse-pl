# 스토어 상품·차별화 — 폴란드어유니버스 (2026-11-09)

출시는 **Talkverse 통합 앱 하나**(com.talkverse.app)로 한다(uk 공지). 이 앱은 통합 앱 안의 폴란드어 패키지(`polish_universe`)이자, 개발·시험용 단독 앱(Zealot·TestFlight)이다. 가격 = `~/talkverse/PRICING.md`(사용자 확정 2026-11-09)의 앱 정가 / 앱 할인가. **등록은 사용자가** App Store Connect·Google Play Console 에서 한다.

## 1. 상품

| 상품 ID | 이름(한국어 표시) | 종류 | 기간 | 앱 정가 | 스토어 판매가(할인가) |
|---|---|---|---|---|---|
| `lang_pl_1m` | 폴란드어 1개월 | 자동 갱신 구독 | 1개월 | 5,500 | **3,900** |
| `lang_pl_3m` | 폴란드어 3개월 | 자동 갱신 구독 | 3개월 | 12,900 | **9,000** |
| `lang_pl_1y` | 폴란드어 1년 | 자동 갱신 구독 | 1년 | 28,500 | **19,900** |
| `lang_pl_life` | 폴란드어 평생 이용권(서비스 운영 기간 동안) | 비소모성 | — | 69,900 | **49,000** |
| `all_1y` | 종합 패키지 1년 — 모든 언어 | 자동 갱신 구독 | 1년 | 112,900 | **79,000** |
| `all_life` | 종합 패키지 평생 — 모든 언어(서비스 운영 기간 동안) | 비소모성 | — | 469,000 | **329,000** |

- 결제 시트는 정가를 취소선으로, 스토어 가격을 크게 보여 준다(`lib/embed.dart` 의 `Purchase.configure`, `lib/screens/paywall_screen.dart`). 앱 안에서 사이트 가격을 안내·유도하지 않는다.
- 옛 평생 상품 `com.talkverse.pl.lifetime`·`lang_pl` 은 판매 중지, 복원 때 `lang_pl_life` 로 인정한다(`lib/data/purchase.dart` `_legacy`).
- 약관 https://talkverse.uk/terms/ · 개인정보처리방침 https://talkverse.uk/talkverse/pl/privacy/
- 통합 앱에서는 공용 결제가 스토어 스트림을 듣고 이 언어 상품을 `Purchase.onPurchaseUpdates` 로 넘긴다(EMBED_GUIDE 5단계).
- **아직 잠근 기능이 없다**(`Entitlement.lockEnabled = false`) — 무엇을 유료로 할지 사용자 결정 대기(굴절어 전략 A10: 무료 = 레벨 0 + 격 매핑 + 코어 + 라임 + 레벨 1 앞부분, 페이월 = 라임 직후).

## 2. 차별화(애플 지침 4.3 대비, `~/talkverse/STORE_DIFFERENTIATION.md`)

### 스토어 설명 첫 줄(안)
> 같은 낱말이 격마다 모양을 바꾸는 말(kawa → kawę → kawy → kawą) — 폴란드어의 7격과 동사 상을 한 편의 회화 안에서 같은 낱말이 다시 나오게 해 몸으로 익히고, sz·cz·rz·ł 소리는 한국어 소리와 1:1 로 견줍니다.

### 폴란드어 전용 학습 도구(지금 앱에 있는 것만)
1. **문자와 발음** — 모음 9(비모음 ą·ę, ó = u, y = 「으」와 「이」 사이), 자음 23(ł = 「우」, w = v), 이중 문자·연음 12(sz·cz·rz·ż·dz·dź·dż와 ci·si·zi·ni·dzi). 칸을 누르면 1초 뒤 음절과 예시 낱말 재생, IPA, 입 모양, 폴란드어·한국어 모음 위치 차트, 조음 위치 그림, 한국어 소리와의 차이.
2. **절벽 단어(레마 기준)** — 폴란드어 대사 말뭉치를 기본형(레마)으로 묶어 센 순위: 136개로 55%, 218개 60%, 594개 70%, 1,939개 80%, 3,000위까지 83.3%. 격·인칭으로 바뀐 모양은 기본형 하나로 세어, 굴절어에서 단어 수가 부풀지 않는다. 20어 단원 타일, 회화에 나온 단어 포함 보기.
3. **회화 리더 — 낱말 해부** — 문장 속 낱말을 누르면 기본형과 뜻(활용형 → 원형), 7격 칩. 학습자 성별 칩(나라면? -łem → -łam)으로 남녀판 문장을 바꿔 본다. 한글 독음은 기본 꺼짐.
4. **문법·동사** — 폴란드어 문법 강의·테스트와 동사 활용.

### 출시 전에 채울 것(지금은 없음 — 설명에 쓰지 않는다)
- 회화 150편(레벨 0~4, 감정 열·남녀판·굴절 반복)은 Claude 초안 단계 — Grok 재작성·Gemini 감수·사용자 통과 뒤 앱 연결. 지금 앱 회화는 11월 초안 7편.
- 회화 음성(남녀 학습자판)은 시험 3편뿐, 장면 컷 없음.
- 조음 위치 그림은 임시 — 출시 전 공용 그림으로 교체.

### 실측 숫자(출시 때 다시 확인)
- 절벽(레마): R1 136 · R2 218 · R3 594 · R4 1,939, 단어 상한 3,000위(누적 83.3%), 앱 단어표 2,495어(이름·비속어·중복 제외).
- 회화: 앱 7편 56턴 / 초안 150편 1,581턴(출시 전 숫자로 바꿀 것). 음성 줄: 시험 68줄.

### 심사 메모 문단(영문, 숫자는 출시 판 기준으로 채움)
> This app is one of a family of language-specific apps by Universal Talking Lab (Talkverse). Each app is built from scratch for one target language for Korean speakers and is NOT a re-skin: the Polish app has its own alphabet & pronunciation module (9 vowels including the nasal ą/ę, 23 consonants, and 12 digraphs and soft spellings such as sz, cz, rz, ł and ci/si/zi/ni), its own grammar tools (the 7 noun cases shown as the same word recurring in different cases inside each conversation, verb aspect pairs, and male/female learner versions of every gendered line), [N] original conversation episodes with recorded audio written for this language, and a vocabulary list measured by lemma from a Polish conversation corpus (136 / 218 / 594 / 1,939 lemmas for 55 / 60 / 70 / 80% coverage, up to rank 3,000). Content, curriculum and UI flows differ between apps; we keep them separate because learners search for and buy one language at a time.

### 스크린샷 순서(고유 화면 먼저)
1. 문자와 발음 — 이중 문자 격자(sz·cz·rz) + 발음 시트(IPA·한국어 비교·모음 차트)
2. 회화 리더 — 낱말 해부(활용형 → 기본형·7격 칩)와 성별 칩
3. 절벽 단어 — 136/218/594/1,939 표와 20어 단원 타일
4. 문법 강의 또는 동사 활용
5. 결제 시트(정가 취소선·할인가) — 마지막. 홈·프로필로 시작하지 않는다.
