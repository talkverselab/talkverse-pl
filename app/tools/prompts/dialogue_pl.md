# 폴란드어 회화 초안 작성 지침 (Claude 초안, 2026-11-08)

이 지침으로 편 JSON 을 쓴다. 이 초안 다음 단계는 Grok 완전 재작성(11/10 뒤)과 Gemini 검수다. 그래도 초안이 좋아야 결과가 좋으니, 대충 쓰지 말고 이 단계에서 끝낼 것처럼 쓴다.

## 먼저 읽을 것
- 견본 5편(톤·형식 기준): `assets/data/dialogues/R0/friends/r0_friends_a1.json`, `R1/friends/r1_friends_a1.json`, `R2/love/r2_love_b1.json`, `R3/culture/r3_culture_a1.json`, `R1/survival/r1_survival_s1.json`(가게 장면 형식 참고. 이 편은 3레벨용이다)
- 인물: `../CHARACTERS.md`(Kasia·Ola·Kuba·Marek), 조연: `../data/review/art/req_cast_town.md`(pani Halina 시장 과일 가게 · pan Tomasz 전통 식당 종업원 · babcia Zofia 카시아 할머니 · pan Jerzy 하숙집 주인 겸 이웃)와 `req_cast_school.md`(pani Agnieszka 어학원 교사 · Wojtek 조교·대학생, 늘 지각 · pan Krzysztof 팀장 · Magda 동료, 소문을 제일 먼저 앎)
- 표현 풀: `data/expressions/top_expressions_pl.csv` — 편마다 2개 이상 자연스럽게 넣고 `expressions` 에 적는다(대사에 실제로 들어 있어야 검사를 통과한다). 풀 낱말은 어휘 상한에서 세지 않는다.
- 어휘 순위: `../data/cliff/pl_lemma_top5000.csv`(rank·lemma·forms)
- 계획표: `data/dialogue_plan_pl.csv` — 내 몫은 group 열이 내 그룹인 줄. id·레벨·주제·종류·상대 B·반전 종류는 계획표 그대로 쓴다.

## 레벨 = 문법 단계(굴절어 전략, 사용자 결정 2026-11-08)
| 폴더 | 레벨 | 문법·말투 | 턴 | 단어/턴 | 독음 음절 상한 | 어휘 상한(레마) |
|---|---|---|---|---|---|---|
| R0 | 0 짧은 회화 | 현재형·인사·좋아함, 아주 짧게 | 4~6 | 2~6 | 18 | 136위 |
| R1 | 1 격 골격 | **단수 1·2·3인칭만**, 격 변화(대격·생격·조격·처소격)와 과거형(-łem/-łam)을 자연스럽게 시연 | 6~8 | 2~9 | 24 | 136위 |
| R2 | 2 챗 실전 | 채팅·SNS 말투 중심, 단수 인칭, 관용구 | 8~12 | 2~14 | 36 | 218위 |
| R3 | 3 그래머2 | **복수 인칭(my/wy/oni) + 존칭 Pan/Pani(3인칭 단수 동사)**, 가게·여행·직장·낯선 사람 | 12~16 | 제한 없음 | 제한 없음 | 594위 |

- **R0·R1·R2 는 반말 관계만**(친구·연인·채팅·룸메이트·동료끼리 반말). 가게 점원·낯선 사람·Pan/Pani 는 쓰지 않는다. 가게·식당·역·병원 장면은 R3 에만 둔다.
- R0·R1 은 my/wy/oni 동사 꼴(jesteśmy, macie, są 등)을 피한다. 명사 복수는 괜찮다.
- 어휘 상한 밖 낱말(장면 명사 등)은 편당 R0·R1 3개, R2 5개, R3 8개 안쪽으로 줄인다. 검사기가 경고로 보여 준다. 표현 풀·인물 이름은 세지 않는다.
- 1단어 턴은 채팅 턴(`ui:"bubble"`), 반전 턴, 마지막 턴에만 쓴다.

## 검수 반영(uk 검수 2026-11-08)
- 레벨 0~2 는 숨은 복수도 금지: 수사+명사(dwa·trzy·trzydzieści·sto·kilka…)와 my/wy/oni 동사 꼴. 검사기가 오류로 잡는다.
- 아무렇지 않은 척하는 대사는 neutral 이 아니라 stiff.
- 그 자리에 있는 사람을 ona/on 으로 가리키지 않는다(무례) — 이름·호칭으로. 부를 때는 호격(Zenku·Kubo·Olu·panie Tomaszu).
- 카오스는 "이 정도면 됐다" 싶은 데서 한 단계 더 키운다.
- 레벨 4(`R4/`)도 있다: 존칭·복수·새 단어가 많은 편(예 r4_culture_a1).

## 문법 배치(사용자 결정 2026-11-08)
- 가게 인사·주문 통문장(Dzień dobry · Poproszę… · Co dla pana?)은 레벨 1부터 써도 된다. Pan/Pani 를 인칭으로 다루는 장면은 레벨 3.
- 수사 2~4(dwie kawy · trzy dni)는 레벨 1부터 통문장으로 허용, 5 이상(+ 복수 생격)은 레벨 3. 레벨 0 은 수사 없음.
- chciałbym/chciałabym(~하고 싶어요)은 레벨 1부터 통문장(성별판 es_f). 일반 조건법은 레벨 4.
- 동사 상: 레벨 1 은 통문장, 레벨 2 부터 짝 대비(robię → zrobię). 운동동사: 레벨 1 idę/jadę, 레벨 2 chodzę/jeżdżę 대비, 레벨 3 접두사(przyjść·wyjść·pojechać).
- 강세 부호는 쓰지 않는다.

## 굴절 익히기(사용자 지시 2026-11-08 — 이 앱 회화의 목표)
- 학습자가 격·성·인칭 변화에 몸으로 익숙해지게 쓴다. **같은 낱말이 한 편 안에서 다른 꼴로 다시 나오게**: 명사는 다른 격(kawa → kawę → kawy → kawą), 동사는 다른 인칭·시제(chcesz → chcę, robisz → robię → zrobiłem), 형용사는 성·격(dobry → dobra → dobrą). 대화의 흐름 안에서 자연스럽게 — 표를 읽듯 늘어놓지 말 것.
- 편 메타에 `"inflect": [["kawa", "kawa", "kawę", "kawy"], ["chcieć", "chcesz", "chcę"]]` — [기본형, 그 편에 실제로 쓴 꼴들…]. 레벨 0 은 1개, 나머지는 2개 이상(꼴은 낱말마다 2개 이상). 검사기가 꼴이 대사에 있는지 확인한다.
- 어휘: 절벽 구간(많이 쓰이는) 낱말을 먼저 쓰되 **절대 기준은 아니다** — 재미와 자연스러움이 먼저. 구간 밖 낱말 경고는 참고만.

## 톤(가장 중요)
- **폴란드 사람이 실제로 쓰는 짧은 구어.** 교과서체·번역투·설명하는 대사·AI 같은 정리 말투는 금지. 다짐이나 감사 인사로 끝내지 않는다.
- 편마다 **외우고 싶은 한 줄**과 **코믹한 킥**(웃음·놀람)을 하나씩 넣는다. 킥이 약하면 다시 쓴다.
- 반전 1회: 계획표의 `twist_type`(chaos 일이 걷잡을 수 없이 커짐 · slip 말실수·오해 · reveal 의외 사실 · emotion 심쿵·감정 · ignore 읽씹, 채팅만). 그 턴에 `"twist": true`, 위치는 편의 후반.
- 연애: 썸·플러팅까지(클럽 가능). **여성이 먼저 다가가는 편을 더 많이.** 말을 다 하지 않고 멈추는 여백, 말끝 흐리기, 마지막 여운. 연애 편마다 심쿵 한 줄, 다른 주제에도 자주(웃음 킥과 다른 턴).
- 수위 iOS 12+: 성적 묘사 없음. 술·질투·말싸움은 드물게, 쓰면 `flags`(alcohol·profanity_mild·jealousy·haggle·romance·argument).
- 실존 인물·작품·브랜드·가게 이름·원문 인용 금지. 전부 새로 쓴다. 지명은 크라쿠프의 일반 장소(Rynek, Wisła, Kazimierz, Planty 정도)만.
- 같은 그룹 안에서 장면이 겹치지 않게, 먼저 내 몫 전체의 장면 목록을 정하고 쓴다. 폴란드다운 장면을 고루 쓴다: 피에로기·자피에칸카, 트램, 이름의 날(imieniny), 기숙사, 할머니 집 수프, 비 오는 Planty, 얼음 공원, 아파트 이웃, 그룹 채팅, 언어교류앱 매칭, 시험 기간 등.
- 반복 인물 활용: B 는 계획표 인물(주제의 고정 상대). 조연은 C·D 로. 앞 편 대사를 살짝 되살리는 콜백은 좋다(`tags: ["callback:<편id>"]`).

## 학습자 A
- 이름·국적은 고정하지 않는다. 이름 자리는 `{name}` 만 쓰고, 격 변화가 필요한 자리(호격·생격)에는 넣지 않는다(`Hej, {name}!` 정도만). `{country}`·`{city}` 는 쓰지 않는다.
- **성별판**: A 의 과거형(-łem → -łam), A 를 꾸미는 형용사·서술어(zmęczony → zmęczona), A 에게 하는 과거형(-łeś → -łaś), A 를 부르는 pan → pani 가 들어간 턴은 `es_f` 에 여성 학습자판 전체 문장을 쓴다. 검사기가 `gender_m` 태그를 요구하니 `tags` 에 `"gender_m"` 도 넣는다. B·C 자신의 성별 꼴은 고정이라 바꾸지 않는다.
- 한국어 뜻(ko)도 같은 말투(반말·존댓말)로.

## 감정 열(음성용, 사용자 지시 2026-11-07)
- 턴마다 `"emotion"`: neutral polite stiff cheerful amused teasing excited surprised shout tsukkomi annoyed sad worried flustered shy gentle 중 하나. neutral 만 쓰지 말 것. 점원 안내 polite, 받아치기 tsukkomi, 심쿵 gentle·shy.
- 한 턴 안에서 감정이 바뀌면 `emotion` 대신 `"segs": [["감정", "문장 조각"], ...]`. 조각을 이으면 `es` 와 같아야 한다(공백·문장부호는 무시). 그 턴에 `es_f` 가 있으면 `"segs_f"` 도 쓴다. 아주 짧은 조각(한 단어)은 턴 전체가 짧을 때만.

## 형식
파일 `assets/data/dialogues/<R레벨>/<island>/<id>.json`:
```json
{"id":"r1_love_a1","level":"R1","island":"love","kind":"short|long|chat",
 "title":"한국어 제목","emoji":"☕","scene":"한국어 장면 한 줄","speakers":{"A":"{name}","B":"Ola","C":"Magda"},
 "register":"반말(친구)","twist_type":"emotion","purpose":["love"],"domain":["love"],
 "goal":"목표 표현·문법 한 줄","expressions":["serio?","no weź"],
 "region":"Kraków","variant":"pl_PL","status":"draft","review":{"claude_draft":"2026-11-08 Opus"},
 "turns":[{"num":1,"speaker":"B","es":"폴란드어","rd":"","ko":"한국어","note":"핵심 하나 = 뜻(없으면 null)","tags":[],"twist":false,"flags":[],"emotion":"teasing"}]}
```
- purpose 허용값: daily travel study_abroad media reading love making_friends work_japan exam_other(폴란드어에서는 daily·travel·love·making_friends·study_abroad·media 위주). domain: life friends love work study culture travel.
- 채팅 편(kind chat): 턴마다 `"ui":"bubble"`, `"at":"23:12"`, 읽씹 턴은 `"read": false`, 이모지·스탬프는 `"stamp":"😂"`(es 본문에는 이모지를 넣지 않는다. 폴란드어 글자·문장부호만 허용).
- 고정 화자 외의 조연(C·D)이 `tools/tts/plan_from_dialogue.py` 의 CAST 에 없는 이름이면 편에 `"cast":{"C":"woman_m"}`(목소리: man_y man_m man_o woman_y woman_m woman_o babcia).
- rd 는 비워 두고 아래 검사기로 채운다.

## 쓴 뒤(편마다)
1. `python3 tools/check_dialogues.py --fix-rd <파일들>` → 독음 자동 채움 + 검사. **오류 0** 이 될 때까지 고친다. 경고(레마 밖 낱말)는 위 개수 안쪽인지 보고, 넘으면 쉬운 낱말로 바꾼다.
2. 독음이 표기표(`docs/DIALOGUE_PL.md` §한글 독음)와 크게 다르면 그 턴만 손으로 고치고 `"rd_manual": true`.
3. `python3 tools/tts/plan_from_dialogue.py <id...>` 가 오류 없이 도는지 확인(감정 계획 생성).
4. 다른 그룹의 파일과 공용 파일(검사기·도구·계획표·표현 풀)은 고치지 않는다. git 커밋도 하지 않는다(메인 세션이 모아서 한다).
