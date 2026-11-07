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

## 어휘 상한 (공통 §2) — 레마(기본형) 절벽, 2026-11-03
- 폴란드어는 굴절이 심해 표면형으로 세면 같은 단어가 격·인칭마다 따로 세져 구간이 부푼다(표면형 예비값 R1 665 · R2 1,147 · R3·R4 미도달). 러시아어앱과 같은 방식으로 **레마로 다시 셌다**: 공개 자막 빈도(2단계 자료, 약 2.4억 토큰) 상위 4만 낱말을 형태소 분석기(공개 폴란드어 소형 모델, 스크래치 venv)로 기본형에 묶어 누적.
- **R1 ≤136 · R2 ≤218 · R3 ≤594 · R4 ≤1,939 레마**(55/60/70/80%; 1,000 레마 = 74.5%, 2,500 = 81.9%). 목록 `data/cliff/pl_lemma_top5000.csv`(rank·lemma·count·cum_pct·forms)(계산 스크립트는 도구 이름이 들어가 저장소 밖 스크래치에 둠).
- 사용자 지시(2026-11-03): 소수언어는 회화 150편·**R3 까지만**. 회화 어휘 상한 = 위 레마 순위(R1 회화는 R1 레마만). 낱말 문맥 없이 분석해 동형이의어·외국 인명이 조금 섞여 있다(예 john 503위) — 사람이 걸러 쓸 것. 자국 영화·드라마 코퍼스(1단계)로 다시 세면 이 값을 바꾼다.
- **대안(사용자 OK 2026-11-03)**: 레마 검사가 어려운 곳(검사기·단어 목록이 표면형인 곳)에서는 **R3 = 활용형(표면형) 상위 약 1,500단어**로 잡아도 된다(같은 자료에서 표면형 70% 지점은 1,865위). 한 검사 안에서는 레마든 표면형이든 한 기준만 쓴다(섞으면 레마 594 ≈ 표면형 훨씬 많음이라 어긋남 — 러시아어앱 조언).
- 검사기(`tools/check_dialogues.py`)는 아직 앱 단어 목록 기준 경고 — 회화 작업 때 레마 목록(우선) 또는 표면형 1,500(대안)으로 바꾼다.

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
- 2026-11-04 턴마다 `lemmas: [[표면형, 기본형, ""]]`(내용어 157개, 단어장 있음 46%) — 저장소 밖 `.local_tools/add_lemmas.py`, 없는 레마 → `data/review/write/missing_lemmas.csv`(uk 세션).
- 2026-11-07 회화 작성 제한 해제 뒤 굴절어는 **레벨별 1편만**(사용자 지시). Claude 초안 `assets/data/dialogues/R1/survival/r1_survival_s1.json`·`R2/love/r2_love_b1.json`·`R3/culture/r3_culture_a1.json`(3편 34턴, `status: draft`, 검사 오류 0). 앱에는 아직 안 들어감(하위 폴더는 pubspec 자산 밖). 여성판은 턴 `es_f`·`rd_f`. 독음 `tools/rd_pl.py`(`check_dialogues.py --fix-rd`). 구간 레마 밖 낱말은 장면 낱말이라 경고로만 둠 — R1 136위 안에는 kawa 도 없다. 레마는 Grok 재작성 뒤에 넣는다.
- 2026-11-07 사용자 지시: 앞으로 쓰는 회화는 턴마다 `emotion`(값 16개 = `~/talkverse/ja/data/tts/PLAN_GUIDE.md`)을 함께 쓴다. 한 턴에서 감정이 바뀌면 `segs`([감정, 본문] 목록)로 나눈다. neutral 만 쓰지 말 것. 이미 쓴 3편의 감정은 `data/tts/plan/` 에 있다.
- 감정 계획은 손으로 쓰지 않고 회화 파일에서 만든다: `python3 tools/tts/plan_from_dialogue.py [편id...]`(턴 `emotion`·`segs`·`segs_f` → `data/tts/plan/`). 3편도 회화 파일로 옮겼다.
