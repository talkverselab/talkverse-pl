# 폴란드어 → 러시아어 세션: 코드 한 벌로 합칠 때의 답 (2026-12-27)

기준: 폴란드어 `16f6cd5`(app/lib) · 러시아어 `~/talkverse/ru/app` 의 12-27 파일. 두 앱의 소스와 서버 목록을 견줘 적었다. **합친 코드로 빌드하거나 기기에서 돌려 본 것은 아니다.** 「제안」이라고 적은 것은 사용자 결정이 아니다.

## 0. 먼저 볼 것 — 틀리면 깔린 앱의 기록이나 이용권이 깨진다

1. **DB 채우기 표시가 다르다.** pl 은 `pl_db_version`(정수, `assets/data/version.json` 의 `db`, 지금 5), ru 는 `ru_db_seeded_v2`(참/거짓). ru 의 `seedIfNeeded` 를 그대로 쓰면 깔린 pl 앱에는 그 표시가 없거나 옛 것이라, 「처음 설치」로 보고 이미 있는 낱말 위에 또 넣으려 하고, 그 뒤로는 새 자료를 안 넣는다. → **pl 방식(번호가 다르면 낱말을 지우고 다시 채움)을 쓰고**, ru 는 옛 표시가 있으면 「번호 0」으로 읽는다.
2. **턴 번호와 말하기 기록.** ru 는 다시 채워도 턴 id 를 그대로 물려받아 `speak_best_<턴 id>` 가 살아 있다. pl 은 기록 이름을 `speak_best_<레벨>/<편>/<줄>` 로 바꿨다. **빌드 26(깔린 앱)은 아직 옛 이름**이고 새 이름은 저장소에만 있다. 둘 중 하나만 고른다 — ru 방식(`replaceTurns`)이 옮길 것이 없어 단순하다. 그때는 pl 의 `_moveSpeakBest` 를 빼고, 말하기 화면도 옛 이름을 읽게 한다.
3. **L0 기록 키가 다르다.** pl `l0_days_v1·v2`·`l0_known_v1`·`l0_runs_v1`·`l0_best_v1`·`l0_bundles_migrated_v1`·`l0_seen_bundles_v1` / ru `l0_days_v1`·`l0_known_v1`·`l0_best_v1`·`l0_bundles_v1`·`l0_reviewed_v2`·`l0_seen_v1`·`l0_last_v1`·`l0_streak_v1`. 이름이 같아도 값의 꼴이 같은지는 확인하지 않았다. ru 화면을 쓰면 pl 기록을 옮기는 코드와 시험이 필요하다.
4. **열람 기록의 문법 화면 이름이 다르다.** pl `grammar/step<번호>` / ru `grammar/lesson<번호>`. 서버의 화면 목록·환불 계산과 글자까지 맞아야 하므로 언어 설정값으로 둔다.
5. **저장 접두·폴더·DB 이름은 언어마다 그대로**(2번 표). 바꾸면 학습 기록이 사라진 것처럼 보인다.
6. **편 id 48개가 두 앱에 똑같이 있는데 내용은 다르다**(예 `r0_life_a3`: pl 피에로기 이야기 / ru 빵집). 그림·녹음·번역·기록을 편 id 만으로 찾으면 섞인다. 언제나 언어 + 편 id 로 찾는다.

## 1. 폴란드어가 더 나은 곳

| 기능 | pl 파일 | 왜 나은가 |
|---|---|---|
| 자료 번호로 DB 다시 채우기 | `data/db/seed_loader.dart`, `assets/data/version.json` | 낱말표를 고치면 번호만 올려 깔린 앱에도 들어간다. ru 는 한 번 채우면 끝(ru 단어 화면은 DB 가 아닌 서버 JSON 을 읽어 덜 아쉽다). 전체가 한 트랜잭션 |
| 장면 그림 찾기 | `services/art_service.dart` `sceneCut` | 시작 때 받은 장면 목록 하나로 찾아 내려받은 그림이면 인터넷 없이 보인다. ru 는 편마다 서버에 다시 묻는다. 컷 나누는 식(`cutNo`)은 두 앱이 같다 |
| 성별 칩 | `services/gender_form.dart`, `widgets/episode_play_pane.dart` | 줄마다 ♂/♀ 를 눌러 다른 성별 문장을 볼 수 있고 바뀐 어미에 색이 붙는다. ru 는 프로필 성별판만 보인다. **칩과 화면은 공용으로**, 어미 바꾸는 규칙은 폴란드어 전용 |
| 문장 속 낱말 | `widgets/lemma_chips.dart`·`word_anatomy_sheet.dart`, `services/word_lookup.dart` | 낱말을 누르면 기본형·뜻·듣기·그림·7격 안내. ru 의 「누적 단어 포함」 노란 줄과 쓰임이 달라 둘 다 둘 수 있다 |
| 녹음을 글자로 찾기 | `services/recorded_audio.dart` | 회화뿐 아니라 같은 문장이 나오는 모든 화면에서 녹음을 쓴다. 문장이 바뀐 줄은 저절로 기기 음성. ru `dialogue_audio` 는 편·줄 번호로 찾고 문장이 다르면 안 쓴다 |
| 문법 스텝 목록 | `services/grammar_content.dart`, `grammar/steps.json` | 스텝의 수와 차례를 서버에서 바꾼다. 내용 없는 스텝은 숨김 |
| 이름 묻기 | `widgets/learner_setup_dialog.dart` | `{name}` 이 든 편에서 이름이 비었을 때 한 번 묻는다 |
| 주제별 단어·표현, 단어 퀴즈 메뉴 | `topic_vocab_screen`·`word_quiz_screen` | 홈에서 바로 연다. ru 홈에는 이 줄이 없다(퀴즈는 절벽 단어 화면 안에서 연다) |

물어본 파일의 역할:

| 파일 | 역할 | 합칠 때 |
|---|---|---|
| `gender_form` | `gender_m` 태그가 붙은 줄을 규칙으로 여성판으로(-łem→-łam, -łeś→-łaś, pan→pani, 독음도) | 폴란드어 전용. 원고에 `es_f` 가 있으면 그것이 먼저 |
| `word_anatomy_sheet` | 낱말을 누르면 올라오는 시트. 격 표 `cases` 는 `tools/i18n/pack_content.py` 와 글자까지 같아야 함 | 화면 공용, 격 표는 언어별(러 6격 · 폴 7격) |
| `vowel_compare_chart` | IPA 모음 사다리꼴에 폴란드어·한국어 모음을 함께 표시 | ru `cyrillic_sound_sheet` 에 같은 쓰임의 그림이 있음. 하나로 하고 좌표만 언어별 |
| `word_lookup` | 기본형 → 낱말표 항목과 뜻. 뜻은 `UiLang.trWord(뜻, 낱말)` 로 옮겨 같은 글자의 다른 뜻이 안 섞임 | 공용 |
| `recorded_audio` | 서버 녹음 목록을 글자로 찾기 | 공용. 글자 고르기 규칙이 키릴·강세 부호에도 맞는지 확인 |
| `grammar_content` | 문법 스텝·언어감각 원고를 서버 → 앱 안 차례로 읽음 | 공용 |
| `curriculum_catalog` | 커리큘럼 단계 JSON 과 무료 경계(`freeSteps`·`freeSenseLevels`) | ru `CurriculumPlan` 과 같은 일. 하나만 남김 |
| `l10n_dict` | 옛 4개 언어 사전. 새 번역 묶음에 없는 문구의 대비책 | 지우기 전에, 묶음에 없고 여기에만 있는 문구를 묶음으로 옮긴다(소스 훑기로 10개쯤: 홈·환불 규정·구매·{0}줄 등, 정확한 목록은 다시 뽑을 것) |
| `lemma_chips` | 문장의 기본형 칩. 원고의 `lemmas` 칸을 읽음 | 공용. ru 원고에는 이 칸 대신 `cliff/episode_words_ru.json` |
| `learner_setup_dialog` | 이름·성별 묻는 창 | 공용 |

나머지 pl 전용 파일: `l0_map`(동네 지도 = ru `home_map`), `leave_guard`(= ru `confirm_leave`), `locked_episode`(= ru `episode_lock`), `letter_sound_sheet`·`pl_phonetics`(폴란드 글자 자료, 언어별), `polish_decor`(장식). `data/account·entitlement·purchase` 는 ru `services/` 의 같은 이름 파일과 짝.

**러시아어 것을 쓰는 편이 나은 곳**: 서버에서 바꾸는 절벽 자료(`cliff_data`, pl 은 CSV 라 새 빌드가 있어야 바뀜), 편 앞의 새 단어 → 문법 한 장, 회화 주제 표 `dialogue_topics.json`, 기기 음성이 없을 때 안내, 뜻풀이가 늦게 와도 연 화면을 지키는 `RedrawOn`, 화자 이름표, 장면 설명의 조사 맞춤(`ko_particle`), 회화 음성까지 미리 받는 `content_sync`, 서명 열쇠가 없으면 출시 빌드 멈춤, `script_publish.py` 의 공개 금지 낱말 검사, 결제의 시험 상품 구분.

## 2. 언어마다 따로 둘 값

| 칸 | 폴란드어 값 |
|---|---|
| 언어 코드 · 말소리 | `pl` · `pl-PL` |
| pubspec 이름(통합 앱 자산 경로) | `polish_universe` |
| 앱 이름 | 폴란드어유니버스 |
| 안드로이드 applicationId · namespace | `com.talkverse.pl` · `com.talkverse.app` |
| iOS 번들 ID · 팀 | `com.talkverse.pl` · `QP8QRMA9CC` |
| 로그인 | client_id `pl`(통합 앱은 `talkverse`), 주소 `talkverse.pl://auth` |
| 상품 | `lang_pl_1m` 3,900 · `lang_pl_3m` 9,000 · `lang_pl_1y` 19,900 · `lang_pl_life` 65,000(정가 5,500·12,900·28,500·92,900) |
| 옛 상품(복원 때 꼭 읽기) | `lang_pl`, `com.talkverse.pl.lifetime` → `lang_pl_life` |
| 시험 상품 | **없음**. `lang_ru_exam_*` 에 해당하는 것을 만들지 말 것 |
| 설정 키 접두 · 기기 폴더 · DB | `pl_` · `Application Support/pl` · `polish_universe` |
| 옛 기기 폴더 옮기기 | `embed_env.dart` `dataDir()` 이 `art` → `pl/art` 로 옮김. ru 에는 없으니 남길 것 |
| 색 | 강조 `#C43D57`, 진한 색 `#A02F46`, 밝은 색 `#E0506A`, 배지 `#D4475A` |
| 시작 화면 글자 | Polski |
| 글자 배지 · 자료 | `Ł` · `pl_phonetics.dart`(모음 9·자음 23·이중 문자와 연음 12), 그림 `assets/images/ipa/` |
| 독음 | 원고의 `rd` 칸, 규칙 `tools/rd_pl.py`. **강세 부호 없음** — 강세 켜고 끄기 단추, 강세 떼기 처리는 폴란드어에서 끔 |
| 낱말 나누기 | 라틴 문자 + ą ć ę ł ń ó ś ź ż (`\p{L}`). ru 의 `[a-zа-яё]` 식을 쓰면 폴란드 낱말이 끊긴다 |
| 남자 화자 이름 | `dialogue_service.dart` `_male`(kuba·krzysztof·wojtek …) |
| 원고 칸 이름 | L0 문장 `pl`·`pl_f`(ru 는 `ru`·`ru_f`), 회화는 둘 다 `es`·`es_f` |
| 숨긴 낱말 | `word_freq_screen.dart` `kHiddenWords` — 활용형 58개는 숨긴 채로(uk 확인) |
| 자료 범위 | 회화 R0 20 · R1 80 · R2 75 · R3 34 · R4 1 = 210편(R5 없음), 절벽 구간 화면 이름은 L0~L3, 커리큘럼 4단계까지 편 있음 |

**단계 이름 주의**: 회화 키 이름표가 다르다. pl R2=중급·R3=고급·R4=최상급 / ru R2=초중급·R3=중급·R4=고급·R5=최상급.

### 폴란드어에 없어야 하는 메뉴

자료가 없어 넣으면 빈 화면이 되는 것:
- **OPI·OPIc 실전연습** — 자료와 상품이 없다. 결제 화면의 시험 상품 줄, `showPaywall(examOnly)` 길도 함께 숨긴다.
- **키보드 연습** — 폴란드 자판 자료가 없다.
- **부록**(그림 낱말 카드 + 키보드) — `wordsets/picture_*.json` 이 없다.
- **키릴 문자와 발음** → 폴란드어는 「문자와 발음」.

사용자에게 확인할 것: **업적(달성률)**. 자료가 따로 필요 없어 폴란드어에도 돌릴 수 있다. 제안 = 둔다(지금 pl 은 「진행」 탭). 「누적 단어 포함」과 편 앞의 문법 한 장은 `cliff/episode_words`·`grammar/points` 자료가 pl 에 없으니 파일이 없으면 저절로 숨게 한다.

거꾸로 pl 에 있는 「표현」 메뉴는 `vocab/travel_expressions.json` 이 있어 그대로 쓴다.

## 3. 그림

- **낱말 그림은 지금도 많이 같이 쓴다.** 서버 목록에서 두 언어가 같은 파일을 가리키는 것이 565장(pl 822장, ru 1,129장 가운데).
- **한국어 뜻이나 순위로 잇지 말 것.** 낱말마다 서버 목록 `/art/<언어>/manifest` 에 적힌 그림만 쓴다. 뜻이 같아 보여도 갈라지는 낱말이 있다: язык(언어·혀) / język, карта(지도·카드) / mapa·karta, форма(형태·제복), счёт(계산서·점수), пост(초소·직위) / post(단식).
- **장면 그림 10컷은 모두 pl 에 쓰지 않는다.** 등장인물이 러시아어판 인물이고, 다음은 배경도 러시아다: `r1_culture_a3`·`r1_love_a3`(크렘린·양파 지붕), `r0_culture_a2`(사모바르 상차림), `r5_travel_b1`(러시아 침대 열차). 이 가운데 `r0_life_a3`·`r1_love_a3`·`r2_love_c6`·`r3_culture_b2`·`r4_culture_a1` 은 pl 에도 같은 id 가 있어 **잘못 붙기 쉽다**.
- **L0 동네 지도도 따로.** pl 은 트램 정류장·단독 주택, ru 는 버스·아파트·자작나무다. 장소 id 10개는 같고 이름이 다르다.
- **음식 그림은 각자 것.** ru 음식 50장과 pl 음식 50장은 그 나라 음식이다. 비슷해 보여도 바꾸지 말 것: 양배추 롤(голубцы / gołąbki), 감자전(драники / placki ziemniaczane), 생강 과자(пряник / pierniki), 오이 절임(солёные огурцы / ogórki kiszone), 양배추 수프(щи / kapuśniak), 만두(пельмени·вареники / pierogi).
- 러시아 것이라 pl 낱말에 새로 붙이면 안 되는 것: дача(다차), баня(러시아식 사우나), Россия(마트료시카를 든 사람 — 「Rosja」 말고는 쓰지 말 것), милиция.
- 본 범위: 장면 10컷, 지도 2장, 나라 색이 있을 만한 낱말 그림 34장. **1,129장을 다 보지는 않았다.** 본 34장에는 읽히는 키릴 글자가 없었다.
- pl 그림에서 이름이 바뀐 낱말: `dala` → `z dala` 는 `art_service.dart` 가 이어 줌. `w zamian` 은 uk 가 이어 붙이기로 함, `odłożyć` 는 그림 없음.

## 4. 서버

| 쓰임 | 주소(`https://auth.talkverse.uk/art` 아래) | 지금 |
|---|---|---|
| 원고 | `/script/pl/index.json` | rev 42, 파일 238개(ru rev 43, 222개) |
| 뜻풀이 | `/script/pl/i18n_content/<언어>.json` | 21개 언어. 원고 rev 와 따로, ETag 로 다시 받음 |
| 낱말 그림 | `/pl/manifest` | 2,139줄 |
| 장면 | `/pl/scene/manifest` | 48컷(15편) |
| 녹음 | `/pl/audio/manifest` | 4,398줄 |
| 커리큘럼 | `https://talkverse.uk/api/curriculum/pl` | rev 3, 무료 문법 2스텝·언어감각 5급 |
| 맞춤 회화 | `https://talkverse.uk/api/script/pl` | |
| 이용권·열람 | `/me/purchases`, `/v1/usage/summary?lang=pl`(auth) | |

- 「서버도 같이」는 같은 서버·같은 그림 창고를 쓰는 뜻으로 읽었다. **경로의 `pl`·`ru` 는 그대로 둘 것** — 빌드 26 과 TestFlight 판이 이 주소를 읽는다.
- 원고 폴더 이름이 다르다: pl `sentences/pl_l0_bundles.json`·`pl_l0_sentences.json`·`grammar/steps.json` / ru `sentences/l0_situations.json`·`l0_sentences_ru.json`. 파일 이름을 바꾸려면 옛 이름도 서버에 남긴다.
- **옛 화면 문구와 옛 뜻풀이 열쇠를 서버 묶음에서 지우지 말 것.** 깔린 앱이 쓴다. 화면 문구를 합칠 때는 두 언어의 문구를 더한다.
- 올리기는 `python3 tools/script_publish.py`(미리 보기) → `--publish`. **언어 경로(`PREFIX`)가 파일 안에 박혀 있다.** 합친 도구는 언어를 꼭 인자로 받게 해서 ru 원고가 `script/pl` 을 덮지 않게 한다. 올리기 전 서버 사본은 `~/talkverse/_backup/`.
- 뜻풀이는 `tools/i18n/pack_content.py`. 낱말별 번역은 `data/i18n/word_fix.json`(열쇠 `낱말|한국어 뜻`).
- `tools/episode_lemmas_pl.py` 를 다시 돌리지 말 것(손으로 고친 칩 55개가 되돌아간다).
- CSV 낱말표 `freq/cliff_words_pl.csv` 는 서버로 안 나간다. 새 빌드에만 들어간다.
- 서버 파일 지우기는 uk 를 거친다.

## 5. 빌드 설정

| 칸 | 폴란드어 | 러시아어 |
|---|---|---|
| namespace | `com.talkverse.app` | `com.talkverse.russian_universe` |
| 서명 열쇠 없을 때 | 디버그 서명으로 빌드됨 | 빌드 멈춤(이쪽으로) |
| `android/build.gradle.kts` | 옛 플러그인의 Kotlin 버전을 1.9 로 올리는 블록 있음 | 없음(ru 가 없이 빌드되면 빼도 되는지 확인) |
| 개인정보 선언 `PrivacyInfo.xcprivacy` | **없음** | 있음 → 합칠 때 pl 에도 넣기 |
| `Info.plist` | `UIStatusBarHidden=false` 가 더 있음. 이름·마이크 안내 문구가 언어별 | |
| `ios_release.sh` | 오류 줄만 나와도 「끝」이라고 할 수 있음 | `EXPORT SUCCEEDED` 로만 판정, `--no-backup` 있음(이쪽으로) |
| 자산 목록 | `curriculum_pl.json`, `version.json`, `images/ipa/`, 회화 폴더(study·survival·travel·work 포함) | 폴더 구성이 다름 |

- 같은 것: Gradle 9.3.1, AGP 9.1.1, Kotlin 2.4.0, Podfile, entitlements.
- 앱 하나에 다른 언어 자산이 딸려 들어가지 않게 자산 목록은 언어별로 갈라야 한다.
- 서명 열쇠는 언어마다 다르다. pl 은 alias `polish`, SHA-1 `1D:3C:DB:8C:…:0E`(`app/CLAUDE.md` §1). 새로 만들지 말 것 — 바뀌면 폰에서 앱을 지워야 한다.
- 저장소 `talkverselab/talkverse-pl` 은 main 에 올리면 GitHub 에서 빌드가 돈다(`release.yml`·`ios-*.yml`). 커밋 제목에 `[skip ci]` 를 붙여 왔다. 러시아어는 가지가 `master`.
- 빌드 번호: 안드로이드 다음 **27**, 아이폰 마지막 **2612251814**. 합친 뒤에도 pl 번호는 이보다 커야 한다.

### 기다리는 일
1. PC 가 열리면(uk 가 알림) 14줄 다시 녹음 `~/talkverse/READY/rerecord/pl.tsv`, 빌드 26 을 PC 에 백업.
2. 새 빌드는 사용자가 말할 때만. 빌드 26 뒤에 고쳤지만 **아직 깔린 앱에 없는 것**: 먼저 뜨는 시작 화면, 그림 내려받기 묻기, 학습 기록 지키기, 이름이 든 문장 번역, 뜻으로 청크 찾기, 낱말표 고침, 그림 컷 고르게 나누기. 합칠 때 빠지지 않았는지 pl 시험(`app/test/`, 마지막 77개 통과)으로 확인.
3. 문화 점검의 중·하 항목은 목록만 있음: `~/talkverse/READY/culture/pl.md`.
4. 확인 안 한 것: 위 2번의 기기 동작, 안드로이드 구독 바꾸기의 실제 구매, TestFlight 판 실행.
