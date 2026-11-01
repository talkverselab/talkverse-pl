# 폴란드어 회화 규칙 — 공통 원칙 링크 + 폴란드어 특이점

공통 원칙(사용자 결정 14건, 2026-11-02): **https://talkverse.uk/talkverse/dialogue-rules/** — 이 문서는 그 원칙을 반복하지 않고 폴란드어에서만 정할 것만 적는다.
생성기 `tools/content_pl.py` · 자동 검사 `tools/check_dialogues.py` · 교차 검수 프롬프트 `tools/make_review_prompts.py`(결과 `docs/review/`).

## 변이·화자
- 기본 변이 = **표준 폴란드어**(`variant: pl_PL`, 크라쿠프 배경 — 어휘·발음은 전국 공통 표준). 방언판(실롱스크·구랄 등)은 만들지 않는다.
- A 민수(한국인 학습자·남) · B 카시아(폴란드 현지인·여, 언어교환 친구) · C 직원·행인(장면마다 다름).
- 말투(공통 §5): 낯선 사이·거래 = **pan/pani 3인칭 존칭**(Czy pan…? / Proszę pani), 친구 = **ty 반말**. R1 에선 B 와 처음부터 반말(언어교환 친구 설정), C 와는 존칭. 존칭→반말 전환 장면은 R2 에서.
- **성별판(공통 §6)**: 폴란드어는 **과거형**(-łem/-łam, -łeś/-łaś)·**형용사·서술어**(zmęczony/zmęczona)·**호칭**(pan/pani)이 화자·청자 성별로 바뀐다. 학습자(A)를 여성으로 바꿀 때 바뀌는 턴에 `tags: ["gender_m"]` 을 달아 두고(A 자신의 -łem, A 에게 하는 -łeś, A 를 부르는 pan), 규칙 치환(-łem→-łam, -łeś→-łaś, pan→pani, -y→-a 형용사)으로 여성판을 만든다. 검사기가 이 형태인데 태그 없는 턴을 오류로 낸다. B 는 여성 고정(자기 -łam 은 치환 대상 아님). 현재는 남성판 하나.

## 턴 길이 (공통 §4 — 언어별로 정함)
- 단어 = 공백 단위. **R1 2~9단어, 독음 24음절 이하 / R2 2~14단어, 36음절 이하 / R3·R4 제한 없음.** 1단어 단답(예 "Tak." "Niegazowaną.") 금지 — 두 단어 이상으로("Tak, to ja." "Niegazowaną, proszę.").
- 폴란드어는 한 단어가 길어(przepraszam, niegazowaną) 미얀마어보다 단어 상한을 1, 음절 상한을 4 올렸다.

## 어휘 상한 (공통 §2)
- 절벽 예비값(talkverse.uk /cliff/18/, 자막 기반 공개 빈도): R1 665 · R2 1,147, 상위 2,500 = 67.2%. 자국 영화·드라마 코퍼스로 다시 산출하면 갱신. 아직 R 열이 앱에 없어 **임시 기준 = 앱 단어 목록**(`freq/lang_es_top.csv` + `vocab/travel_words.json`), 검사기는 목록 밖 어형을 **경고**로만 낸다(굴절형은 어간 4자 일치면 같은 단어로 봄). R 열이 생기면 오류로 올린다.

## 한글 독음 표기표 (rd)
원칙: 소리 나는 대로, 한글 외 문자 금지(검사기 오류). 강세는 끝에서 둘째 음절이지만 표기하지 않는다.

| 폴란드어 | 독음 | 예 |
|---|---|---|
| w | ㅂ(유성 v) — 어말·무성음 앞은 ㅍ | woda 보다 · w sobotę 프 소보테 · Kraków 크라쿠프 |
| ł | **우/워**(w 음, ㄹ 아님) — 자음 앞·어말은 받침 ㅜ 없이 "우" | złoty 즈워티 · Główny 그우브니 · pół 푸우 |
| l | ㄹ(ㄹㄹ) | lato 라토 · blisko 블리스코 |
| sz / ż / rz | 슈 / ㅈ(유성) / ㅈ | szkoda 슈코다 · już 유시(어말 무성화 → 시) · przepraszam 프셰프라샴(p 뒤 rz 는 무성 → 셰) |
| cz / c / ć(ci) | ㅊ / ㅊ(ts→ㅊ·츠) / 치 | cztery 치테리 · co 초 · cześć 체시치 · ciasto 치아스토 |
| ś(si) / ź(zi) / dź(dzi) | 시 / 지 / 지 | jesteś 예스테시 · dziękuję 지엥쿠예 · dzień 지엔 |
| dz | ㅈ(유성 dz) | bardzo 바르조 |
| ch / h | ㅎ(어말·자음 앞은 '흐') | chleb 흘렙 · złotych 즈워티흐 |
| ń(ni) | 니/ㄴ | pieniądze 피에니온제 · dzień 지엔 |
| ę | 어중 **엥**(비음), 어말 **에**(구어에서 비음 약화) | dziękuję 지엥쿠예 · kawę 카베 · się 시엥 |
| ą | 어중 **옹**, 어말 **옹**(kartą 카르통) | są 송 · gazowaną 가조바농 |
| y | ㅣ(이) | ty 티 · dobry 도브리 |
| ó / u | 우 | ósma 우스마 · super 수페르 |
| j | ㅇ(y 반모음) — 이·예·야·요 | jestem 예스템 · jutro 유트로 · jabłka 야프카 |
| 어말 무성화 b·d·g·w·z | ㅂ·ㅅ·ㅋ·ㅍ·ㅅ | chleb 흘렙 · już 유시 · Kraków 크라쿠프 |
| 무성음 앞 유성음 동화 | 무성으로 | w sobotę 프 소보테 · wczoraj 프초라이 · z Korei 스 코레이 |
| 자음군 | 모음 'ㅡ' 삽입 최소화, 받침 활용 | trzy 치(tš) · Przyniosłem 프시니오스웸 · wszystko 프시스트코 |

## 검수 (공통 §13)
① `python3 tools/check_dialogues.py` 오류 0 → ② `python3 tools/make_review_prompts.py` 로 프롬프트를 만들고 **사용자가 Grok·Gemini 에 붙여 넣어** 결과를 `docs/review/<날짜>_result_*.md` 에 저장(세션에 두 모델 API 키 없음) → ③ 지적 반영 → 원어민 검수 전까지 편 `status: draft`.

## 현황
- 2026-11-02 L1(R1) 7편 56턴 자체 제작, 자동 검사 오류 0(경고 = 단어 목록 밖 어형, 임시 기준), 교차 검수 대기(`docs/review/2026-11-02_prompt.md`). 칸 이름 `es` 는 공용 DB 내보내기 변환기에서 `tl` 로 바꾼다(공통 §12). 편 메타 `level`(R1)·`purpose[]`·`domain[]`·`region`·`scene`·`variant`·`register`, 턴 `twist`·`flags[]`·`tags[]` 포함.
