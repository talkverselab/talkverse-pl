## ★ 러시아어·폴란드어 세션이 맡음 (2026-12-27, 사용자 결정)

- 앱과 코드는 두 벌 그대로 두고 나은 기능만 서로 옮긴다. 세션 상태·할 일은 `~/talkverse/ru/HANDOFF.md` 첫머리.
- **러시아어앱에서 옮긴 것(다음 빌드 27 부터, 기기 확인 안 함)**: 달성률 탭·홈 띠·배지 20개(저장 이름 `ach_*` 새로 만듦, 전에 공부한 날도 셈), 회화 소리 미리 받기(학습자 성별판), 장면 설명 조사, 상대역 줄이 성별판에서 기기 음성으로 나오던 것, 남자 이름 5개(Tomek·Dawid·Filip·Kamil·Paweł) 목소리, 로그인 단추 거르기, 서명 키 없으면 출시 빌드 멈춤, `ios_release.sh` 성공 판정, `PrivacyInfo.xcprivacy`. 시험 84개.
- 서버 원고 rev 43(화면 문구만 더함, 백업 `~/talkverse/_backup/pl_script_rev42_20261227`). `extract_ui.py` 는 이제 옛 문구를 남긴다 — 깔린 앱이 서버 묶음을 쓰므로 지우지 말 것.


- **12-29 유료 내용 잠금 확인**: 회화 첫 화면 카드는 마지막으로 연 편이 잠겨 있으면(이용권 끝남) 열린 편을 보임(`Entitlement.cardDialogue`), 문장 찾기는 잠긴 문법 스텝 예문을 뺌(지금은 1스텝 내용뿐). 시험 `search_lock_test.dart`. 다음 빌드부터, 폰 확인 전.

## ★ 러시아어 세션에 인계 (2026-12-27, 사용자 결정 — uk 전달)

- **러시아어·폴란드어 앱 코드를 한 벌로 합친다**(기준 = 러시아어, 폴란드어가 더 나은 곳은 폴란드어 것). 그림·서버는 같이 쓰고 스토어 앱(번들 ID·상품)은 따로. 합치는 일은 러시아어 세션이 하고, 이 세션은 닫힌다. **합칠 때 볼 것은 모두 `MERGE_ANSWERS.md`** — §0(깔린 앱의 기록이 깨질 수 있는 여섯 가지)부터 읽을 것.
- **하던 일 없음.** 앱 코드는 16f6cd5 가 마지막, 서버 원고 rev 42, 시험 77개 통과(12-26). 돌던 백그라운드 작업·예약 없음.
- **커밋 안 된 파일 정리(12-27)**: 도구가 만든 변경 5개는 되돌리고, 번역 작업 중간 파일·참고 그림·전달문은 저장소 밖 `~/talkverse/_backup/pl_uncommitted_20261227/` 로 옮김(되돌린 변경은 그 안 `tracked.patch`). 앱에 쓰이는 것은 없음.
- **마지막으로 끝낸 일(12-26, 다음 빌드부터)**: 낱말표 — 활용형 58개·겹친 okay·samobójstwo 를 카드에서 숨김(`kHiddenWords`, 숨긴 채 두기로 uk 확인), 기본형·뜻 고침, 새 뜻 번역 21개 언어는 서버에도 올림(d6484c9·cbd6b7e·df8441b·16f6cd5). 회화 그림 — 대사를 컷 수로 고르게 나눔(8c65104, `test/scene_cut_test.dart`). 기기 확인은 안 함.
- **기다리는 일**: ① uk 가 PC 열렸다고 하면 14줄 다시 녹음(`~/talkverse/READY/rerecord/pl.tsv`)·빌드 26 PC 백업 ② 새 빌드(안드로이드 27)는 사용자가 시킬 때만 ③ 다음 아이폰 올리기 전에 `tools/ios_release.sh` 를 러시아어 판(`EXPORT SUCCEEDED` 로만 판정)으로 ④ `PrivacyInfo.xcprivacy` 가 폴란드어에 없음 ⑤ odłożyć 그림 없음, w zamian 그림은 uk 가 이어 붙임.

## ★ 지금 상태 (2026-12-25, lab 계정)

- **앱 켜기(12-25 밤)**: 시작 화면(「Polski」+도는 표시)을 먼저 그리고 서버 원고(3초까지)·그림 목록(10초까지)·낱말 저장은 뒤에서 함께 돈다(`lib/embed.dart` `_startupWork`, 시험 `test/startup_test.dart`, 통합 앱 방식 포함). **빌드 26·TestFlight 2612251814 에는 없음** — 다음 빌드부터. 기기에서 켜 보지는 않음. 늦게 온 원고는 열려 있는 회화 목록·커리큘럼·성과 화면에도 바로 보임(`test/late_script_test.dart`). 통합 앱에서 빠지던 L0 동네 지도 그림 경로도 고침.
- **그림 내려받기 묻기(12-25 밤)**: 첫 실행에 장수·크기를 보이고 「지금 받기 / 나중에」 — 누르기 전에는 안 받음, 「나중에」는 멈춤. 이어 받기 = 프로필 → 설정 → 「그림 내려받기」. 같은 그림 버전이면 켤 때 다시 묻지 않고, 그림이 바뀌면 한 번 더 묻는다. 새 문구 9개는 21개 언어 묶음(앱 안)과 서버 원고 **rev 40** 에 있음(백업 `~/talkverse/_backup/pl_script_rev39_20261225_i18n`). 시험 `test/sync_consent_test.dart`. 받기·멈춤을 빨리 번갈아 눌러도 마지막에 누른 대로(`_stops`), 크기는 서버 그림 870장을 모두 재서 맞춤(폰 약 16MB·태블릿 약 19MB, 전에는 23·27로 표시). 다음 빌드부터.
- **낱말 그림(12-26)**: 낱말이 정확히 맞을 때만 보인다 — 순위로 찾는 길을 `art_service.dart` 에서 없앰(화면들이 순위를 넘기지 않아 실제로 잘못 붙은 것은 0개였음). 낱말표에 보통 사람 이름 없음, 고유명사는 Jezus·Chrystus·Mikołaj(산타클로스)·나라·도시 등 7개. 시험 `test/word_art_test.dart`.
- **학습 기록 지키기(12-26)**: 자료 번호(`version.json` db)가 올라 회화를 다시 채워도 배운 문장·즐겨찾기·복습 횟수가 (레벨·편·턴 번호)로 새 턴에 되붙는다(`seed_loader.dart`, 한 트랜잭션). 말하기 연습 최고 단계(`speak_best_…`)도 턴 id 대신 같은 이름으로, L0 「본 묶음」은 차례 대신 묶음 id(`l0_seen_bundles_v1`)로 바꾸고 옛 기록은 한 번 옮김. 낱말 외움·퀴즈 틀림은 낱말 글자로 저장돼 문제없음. 번호는 올리지 않음(db 4). 시험 `test/keep_progress_test.dart`. 기기에서 확인은 안 함, 다음 빌드부터.
- **낱말표 고침(12-26)**: `cliff_words_pl.csv` 에서 자막 조각·영어 낱말 23개와 중복 1개를 빼고(순위 번호는 그대로), 철자·꼴 6개(cię·muszę·proszę·wynoś się·z dala·dowiedzieć się)와 뜻 9개를 바로잡음 → 2,469개. 거친 말 8개(kurde·cholernie·szlag·idiota·palant·frajer·wariat·baba)와 seksualny 는 `word_freq_screen.dart` `_kHidden` 으로 안 보임. 새 뜻 번역 9개×21개 언어는 `word_fix.json` 과 서버 i18n_content(백업 `_backup/pl_i18n_content_20261226`). 자료 번호 db 5. 뺀·바꾼 낱말 표 `READY/hints_run/renamed/pl.tsv`. głupek(가벼운 「바보」, 회화 네 편의 낱말)은 남김. 다음 빌드부터.
- **같은 글자 뜻 가르기(12-26)**: 한국어 뜻이 같은 다른 낱말은 `data/i18n/word_fix.json` 의 「낱말|뜻」 열쇠로 낱말마다 번역을 따로 싣는다(화면의 한국어 뜻은 그대로). 이번에 33개 더함 → 77개, 서버 i18n_content 에 올림(백업 `_backup/pl_i18n_content_20261226b`). brzuch·butelka·przeprosiny 등은 전부터 갈라져 있었음. 회화 낱말 칩·낱말 풀이·새 단어 카드는 낱말 열쇠를 안 쓰고 있어 `WordLookup.gloss` 로 고침(다음 빌드부터). 번역이 빠진 낱말 0(21개 언어).
- **이어 붙인 글·뜻으로 찾기(12-26)**: 그림 글자나 틀(trf)에 뜻을 이어 붙일 때는 먼저 `tr()` 로 옮긴다(숫자로 시작하는 메모 7개·격 이름 7개·제목 1개가 한국어로 남던 것 — 깔린 앱은 `pack_content.py` 가 이어 붙인 꼴도 실어 고침). 청크 검색은 고른 화면 언어의 뜻에서도 찾음(다음 빌드부터). 문장에 없는 표현의 메모 6개 고침, 원고 rev 42(백업 `_backup/pl_i18n_content_20261226f`).
- **기다리는 일**: PC 가 열리면 14줄 다시 녹음(`~/talkverse/READY/rerecord/pl.tsv`)과 빌드 26 PC 백업, 새 빌드(안드로이드 27)는 사용자가 말할 때만.
- **낱말 뜻 2차 확인(12-26)**: 회화 낱말 칩 55개의 기본형을 바로잡음(zdjęcie 사진이 zdjąć 벗다로 나오던 것 등), 문장을 고친 뒤 남은 메모 7개 고침, zamknij 「닥쳐라」 뺌, zły 에 「화난」 더함. 원고 rev 41·번역 묶음 서버에 올림(백업 `_backup/pl_i18n_content_20261226e`), 단어표의 한국어 뜻은 다음 빌드부터. `tools/episode_lemmas_pl.py` 를 다시 돌리면 이 칩들이 되돌아가니 돌리지 말 것. `pack_content.py` 는 낱말 뜻 자리에 화면 문구가 나오면 멈춘다.
- **이름이 든 문장(12-26)**: 이름 자리({name}) 문장 67개가 영어 밖의 20개 화면 언어에서 영어로 나오던 것을 `ui_lang.dart` 에서 고침(나중에 얹은 묶음의 틀이 이김, 시험 `ui_lang_test.dart`). 서버 자료로는 못 고쳐서 빌드 26 에는 그대로 있음 — 다음 빌드부터.
- **회화 번역 밀림(12-26)**: 포르투갈어 29줄을 제자리로, fil 2·th 2·km 1·ja 1줄 바로잡음, 서버에 올림(백업 `_backup/pl_i18n_content_20261226d`).
- **최종 빌드 26**(Android) https://apps.talkverse.uk/PIaqQ/1531 — 커밋 fe944d6, 서버 원고 rev 39(tv_01 전화번호 여덟 자리에서 끊기게, 8·9·10줄). PC 백업은 아직(PC 재개 뒤). 다음 번호 27.
- 끝난 일: 조연 이름 rev 36 · 문화 점검 `~/talkverse/READY/culture/pl.md`(상 2편은 고침 rev 37, 중·하는 목록만) · release.yml · 안드로이드 구독 바꾸기(fca2312, 스토어 실구매 확인은 안 함) · tv_01·02 고친 판 rev 38.
- **아이폰 TestFlight 2612251814**(0.1.0) — 안드로이드 26 과 같은 커밋 fe944d6, 12-25 18:17 올림. 심사 제출 안 함, 애플 처리 결과·기기 실행은 확인 안 함. .ipa 는 정리했고 PC 백업 없음(필요하면 같은 커밋으로 다시 빌드).
- 기다리는 일(uk 가 알림): 다시 녹음 14줄 `~/talkverse/READY/rerecord/pl.tsv`(PC 차례).

# HANDOFF — talkverse-pl (폴란드어유니버스)

_전체 다시 씀 2026-11-03, 상태 표 2026-11-06 갱신. 공통 절차 = `~/talkverse/LANG_APP_REPLICATE_PROMPT.md`(①캐릭터 → ②UX/UI → ③아이패드 빌드 → ④회화는 사용자 지시 뒤). 앱 규칙 = `app/CLAUDE.md`._


## ★ 필수 회화 10편 검수·번역 (2026-12-25, 번역 정지 풀림·검수 지시 — uk)

> **12-25 덧붙임**: uk 지시로 tv_01·02 고친 판도 앱 자산·서버에 올림(rev 38) — 고친 세 줄은 녹음 전까지 기기 음성. 다시 녹음할 줄 전체(이 세 줄 + 문화 점검 상 2편 8줄)는 `~/talkverse/READY/rerecord/pl.tsv`, PC 차례는 uk 가 알림. 녹음 뒤 「reviewed 를 assets 로 옮기기」 단계는 이미 끝남.

- **검수 끝**: 01~05·06~10 두 건(M6 크롬 9226 `READY/gemini_turn.py`, 프롬프트·답 읽기 Opus 5.6 = `claude -p --model claude-opus-5-6`). 프롬프트·답·판단 `app/data/newdlg/TV/review_*`. 커밋 0c40e1e.
- **6~10편 앱 자산으로**: `R1/friends/tv_06·09`, `life/tv_07·08`, `survival/tv_10`(무료, `usage_test` 71 → 76). 새로 쓸 편 없음.
- **⚠ 다시 녹음할 세 줄(음성 = PC 작업, uk 가 사용자에게 묻는 중 — 그 전에는 녹음 걸지 말 것)**: 고친 판은 `app/data/newdlg/TV/reviewed/tv_01·02.json`, 앱·서버는 옛 판 그대로.
  | 편·줄 | 화자 → 목소리 | 새 대사 | 옛 대사 |
  |---|---|---|---|
  | tv_01 14 | A(학습자) → `am`(_m) · `af`(_f) 둘 다 | Jak to? Mam ten numer zapisany jako Ja! | Jak to? Mam ten numer pod "Ja"! |
  | tv_01 15 | C Kuba → `kuba`(_m·_f 둘 다) | Spoko. Sam go wpisałem. Ja to ja! | Sam to wpisałem. "Ja" to ja! |
  | tv_02 2 | B Kasia → `kasia`(_m·_f 둘 다) | O ósmej. Spotkajmy się o wpół do ósmej. | O ósmej. Spotkajmy się wpół do ósmej. |
  녹음이 끝나면 reviewed 판을 `assets/data/dialogues/R1/friends/` 에 덮어 → 바뀐 줄 번역(이미 `content_tr/*/tv*.json` 에 있음) → 서버 올림.
- 번역: 남은 뜻풀이(필수 회화 10편 + tv_01·02 고친 줄) 21개 언어를 Opus 5.6 으로. vi 화면 언어 뱃지 2문구 `extra.json` 에 넣음.

## ★ 필수 회화 5편 (2026-12-19 끝 — 빌드만 남음, 절차 `~/talkverse/READY/TV_ESSENTIAL_ROLLOUT_20261214.md`)
- **원고 = Fable 하위 에이전트 작성**(12-19, 12-14 은 Fable 한도로 실패): `app/assets/data/dialogues/R1/friends/tv_01·02`, `life/tv_03·05`, `survival/tv_04`(`series: 토크버스 필수 회화`, `free: true`). 커밋 8af641c, 서버 원고 rev 34(12-14 뱃지 문구 20개 언어도 함께).
  1 숫자 · 그건 누구 번호야 / 2 시간 · 여덟 시 반이 아니야 / 3 요일 · 그럼 언제 만들어 / 4 돈 · 잔돈 없으세요 / 5 큰 숫자 · 천 즈워티짜리 집.
- 검사기 남은 오류 = 「R1 에 복수(수사)」·「턴 수 6~8」뿐 — 시리즈 사양(숫자 주제·14줄 안팎)이라 예외로 둠. `pubspec.yaml` 에 `R1/survival/` 자산 추가, `test/usage_test.dart` 무료 편 66 → 71, `tool/usage_catalog.json` 다시 만듦.
- **제미나이 검수 못 함**: pl 크롬(M4 9249, `~/chrome-grok-pl`)이 꺼져 있고 구글 로그인 전. 로그인되면 Opus 하위 에이전트로 1회(Fable 이 짚은 자신 없는 곳: tv_01 10·14턴, tv_02 2·11턴, tv_03 14턴 일요일 가게, tv_04 값, tv_05 8턴 czynsz). `tools/gemini_send.py` 는 vi 의 블록별 답 읽기 식으로 고침.
- **그림 요청서** `~/talkverse/READY/pl_tv_scene_request_20261219.md`(5편 38컷, 「Fable 작성 원고」 표시).
- **앱 코드**(827a639): series → R1 맨 위 「⭐ 토크버스 필수 회화 ★필수」 줄. **빌드는 사용자 일괄 때**(빌드 25 에는 코드가 없어 지금은 각 주제 줄에 섞여 보임). 화면 컷도 그때.
- 번역 남음: 5편 제목·장면·뜻 20개 언어, 뱃지 문구 vi 화면 언어(번역 정지 중).

## ★ 지금 상태 (2026-12-13, uk 「외부 앱 리뷰 수정 + L0 동네 지도」 끝 — uk 가 닫을 때까지 대기)
- **최종 빌드 25**(Android) https://apps.talkverse.uk/PIaqQ/1410 — 커밋 abd71b9, 서버 원고 rev 33, PC 백업 `-b25.apk`(빌드 24 = 1406 은 지도 핀이 좁은 화면에서 겹치던 판). iOS 는 올리지 않음(통합 앱은 uk).
- 고친 것(외부 리뷰 `READY/app_review_26_20261213.md` 의 pl high·mid): 구매 예외·복원 30초 제한·기한 지난 구독은 「복원됨」 아님·영수증 400 만 버림·안드로이드 구독 바꿀 때 옛 구독 넘김(kk 본보기)·결제창 X·해지 안내 「설정」·상품 못 받으면 구매 단추 숨김·무료 범위 문구를 실제 잠금대로(왕초보 전부·초보 절반·중급부터 다섯 편)·탈퇴 창에 「구독은 스토어에서 따로 해지」·로그인/탈퇴 20초 제한·이용 기록은 공용 원본 복사(로그인 때만, 로그아웃·탈퇴 때 clear)·마이크 권한+음성 인식 선언·음성 인식 실패를 기억하지 않음·뒤로 갈 때 소리·마이크·영상 멈춤·시작 그림 목록 10초 제한·듀오 좌우 여백(vi 의 DisplayFeatureInset)·문제 풀이 중 뒤로 가기 확인(LeaveGuard)·연속 학습 칩 실제 일수·APK 설치 권한·FileProvider·자체 업데이트 코드 뺌·Gradle 9.3.1/AGP 9.1.1/Kotlin 2.4.0·`docs/store/data_safety.md` 를 사실대로(이용 기록·음성 인식 경로).
- 해당 없음: 종합 이용권 저장 칸 덮어쓰기(pl 은 이미 합침), 「N% 열람하면 환불 불가」 문구(pl 에 없음).
- 남김(사용자·uk 결정): 구독 기한을 기기에서 계산(서버 확인 구조 — ko·vi 도 그대로), 이메일 로그인 노출(사용자 11-02 지시로 둠), PrivacyInfo.xcprivacy(pbxproj 등록 필요 — 통합 앱 uk), 내려받기 「나중에」가 뒤에서 계속 받음(사용자 11-04 지시), 릴리스 디버그 키 폴백(새 키 금지 — 스토어 키 결정).
- **L0 동네 지도**: L0 문장 207개를 17개 상황 묶음(`assets/data/sentences/pl_l0_bundles.json`, 12~15문장)으로 나눔 — 문장·음성은 그대로, 「n일차」 = n번째 묶음. 옛 일차 기록은 `L0Progress.migrate` 가 한 번 옮김(l0_days_v1 → v2). 장소 10곳(`assets/data/map_places.json` = ko 의 id·ix·iy 그대로, 편의점→가게·버스 정류장→트램 정류장), 그림 = 서버 `art/map/pl/l0_town.jpg`(12-13 학교 깃발 지움·초록 십자 판)를 `assets/images/map/l0_town.jpg` 로. 지도 위젯 `lib/widgets/l0_map.dart`(핀 44pt, 장소 점 한가운데, 가로 500 미만이면 이름표 숨김 — 듀오 컷 `READY/shots/pl/l0_map_en.jpg`). 화면 찍기 도구 `tools/pane_shots.py` 는 ko 판(새 Flutter 는 print 가 안 넘어와 시뮬레이터 로그를 읽음), 시뮬레이터 이름이 바뀜(TV-Duo 500B59CE…).
- 다시 열리면: 실기기 확인(안드로이드 마이크 권한 창·결제창 X), 「jestem gorący」 12+ 사용자 답.
- **2026-12-13 18:57 새 회화 50편 VoxCPM2 음성 생성 시작(문법 세션)**: r1_*_n 20·r2_*_n 30(520턴·1,040줄·808조각), 2060, 후처리 2단계, `~/tts_work/pl/run_1213/`(go.sh·run.log·done.txt, 멈춤 PAUSE), 52286c5(vox 경로·계획 50·CAST 이름표 45). 학습자 여자판 이름은 voices.json 대로 Emma(앱 기본 Stella 와 다름 — 사용자 결정 전 그대로). 끝나면 실패 편 다시 묶기(`cd app && TTS_ENGINE=vox TTS_POST=2 ~/.venvs/tts_zh/bin/python tools/tts/pack.py ~/tts_work/pl/run_1213/wav <편> --upload`) 뒤 `app/data/tts/audio_pl.json` 커밋([skip ci]). 그 전에는 audio_pl.json 커밋하지 말 것.

_아래는 지난 기록._

## ★ 지금 상태 (2026-12-10, 세션 닫음 — uk: 화면 리뷰 끝난 세션은 일단 닫기, 사용자 지시)
다시 열기 `~/logs/rc/start_pl_lab.sh`. 열면 `~/talkverse/CHANGES.md`·`NOTICES.md` 먼저.
- **최종 빌드 23**(Android) https://apps.talkverse.uk/PIaqQ/1316, PC 백업 `polish_universe-latest.apk`·`-b23.apk`(빌드 22 는 PC 가 꺼져 백업 없음), `~/talkverse/BUILD_DONE.tsv` 기록. **서버 원고 rev 32**, 뜻풀이 묶음 21개 언어 12-10 다시 올림.
- **화면 리뷰 통과**(uk 2차, `~/talkverse/READY/shots/pl/REVIEW.md`, 컷은 빌드 17 기준 + 로그인 ko 한 장은 빌드 19 코드로 다시). 점검표 `~/talkverse/READY/pl.md`.
- 빌드 22·23(uk 12-10 영어 화면 네 곳, `READY/EN_SCREEN_CHECK.md`): 언어감각 💡 설명·뜻 줄·각주를 tr() 로, 영상 아래 「자막은 한국어」 안내(한국어 화면 제외), 모음 그림의 한국어 점·범례·「vs 한국어」 제목과 「한」 독음 단추는 한국어 화면에서만, 영어 「1 episodes」→「1 episode」·「every 1 month」→「every month」(`l10n.dart` `_enCount`), 화면 언어 제목 번역. 어근·접사 메뉴는 없음. 컷 `READY/shots/pl/en_check/`, 확인용 시험 `integration_test/en_check_test.dart`.
  - 사용자 결정 남음: 언어감각 영상에 한국어 자막이 박혀 있음(안내 한 줄만 넣음). 모음 그림 내용(폴란드어 vs 한국어 비교) 자체는 손대지 않음.
- 빌드 21 에 더 들어간 것(uk 12-10 셋째, NOTICES 10:55): 토크버스 커리큘럼 단계 설명 4개·단계 이름 1~10단계를 21개 언어로(`curriculum_pl.json` desc 는 뜻풀이 검사가 안 읽는 파일 — 설명을 바꾸면 `extra.json` 에도 넣을 것). 로그인 en·커리큘럼 en 컷으로 확인(`READY/shots/pl/` 32·37).
- 빌드 20 에 더 들어간 것(uk 12-10 둘째 확인): 로그인 동의 문구·약관 링크를 버튼 바로 밑으로(영어 화면에서 링크가 스크롤 아래로 밀려 있었음), 문법 예문 머리 「회화N · 제목」을 화면 언어로, 글자 설명 시트의 예시 낱말 뜻(16개는 `word_fix.json` 에 추가)을 화면 언어로·「한글 표기」 줄은 한국어 화면에서만. 문법·언어감각·글자 설명 본문은 21개 언어 다 있음(한글 독음 rd 는 한국어 화면에서만 보임).
- 빌드 18 → 19 에 들어간 것: 언어감각 이름 S1~S10 되돌림(uk 정정), 로그인 화면 동의 문구 + 이용약관·개인정보처리방침 링크(NOTICES 12-10 00:00), 접미사 owi 뜻 20개 언어 바로잡음.
- 닫기 전 확인(uk 12-10): 이용권 창은 열 때 상품을 받고(이미 받았으면 건너뜀) 스토어 확인 5초+10초 제한·「다시 시도/닫기」 있음 / 아래 탭 이름은 `tr()` 로 영어 화면에서 Home·Study… 확인 / 화면 언어를 바꿔도 내려받기 화면이 다시 안 나옴(`SyncScreen.passed`, 4acb62b).
- **다시 열면 할 일**: ① 실제 기기 확인(한 번도 안 함) ② 사용자 답 기다리는 것: 「jestem gorący」 장면을 12+ 에서 뺄지.
- **남은 작은 것**: 영어 「First meeting」(홈 카드)/「First Meeting」(학습 탭 머리) 대소문자. 첫 실행 내려받기 화면은 시뮬레이터에서 못 찍음(그림이 이미 있어 넘어감). 화면 문구 틀 16개(개발용 로그 「…실패 {0}」·「{0}요일」)는 번역 없음 — 화면에 안 나옴.
- **번역 상태(12-10)**: 뜻풀이 6,669문장·화면 문구 660줄 21개 언어 빈 곳 없음. 원어민 검수 없음.
- **동음이의어 구조**(12-09): 한국어 뜻이 같은 다른 낱말은 `app/data/i18n/word_fix.json`(「낱말|뜻」 열쇠 20개 × 21언어) → `pack_content.py` 가 묶음 `c` 에 넣고 앱은 `UiLang.trWord(뜻, 낱말)`. 대조표·지적은 `app/data/i18n/hom_check/`(커밋 안 함, 버려도 됨).
- **커밋 안 한 파일**(이 세션 것 아님·버려도 되는 작업 파일): `app/data/review/grok/first.txt`·`app/data/review/new/page/index.html`·iOS `Package.resolved` 둘(이전부터 있던 변경), `RELAY_from_hanja.md`, `app/data/i18n/gloss_fix/`·`scene_you/`·`hom_check/`(번역 작업 파일), `app/data/review/scenes/rejected/`, `data/review/art/cast_town_v1*`·`ref/`(그림 세션 것).
- 빌드 산출물은 `flutter clean` 으로 지움. 시뮬레이터는 쓰고 끔.

_아래는 지난 기록._

## 2026-12-08 다시 시작 — 뜻풀이 21개 언어 끝 · 빌드 14 · 화면 찍기만 남음
- 뜻풀이 번역(6,669문장) 21개 화면 언어 모두 끝, 서버 `script/pl/i18n_content/<코드>.json` 에 올림. `~/talkverse/TR_DONE.tsv` 기록. 원어민 검수 없음.
- 올리기 `python3 tools/i18n/pack_content.py [코드…] --upload` — 묶음 10개가 안 찬 언어는 건너뜀, 색칠 표시가 둘로 나뉜 줄(분리 동사)은 받음.
- 빌드 14(Android) https://apps.talkverse.uk/PIaqQ/1041 — 평생 65,000 · 12+ 숨김 낱말 7개(`word_freq_screen.dart` `_kHidden`) · 공용 메뉴 번역표. 기기에서 직접 열어 보지 않음.
- 심사 점검표 `~/talkverse/READY/pl.md`(uk 판정은 그 파일 맨 아래).
- **남은 것: 화면 찍기** — `~/talkverse/READY/shots/wait_turn.sh pl` 로 줄을 서 있다(직접 만든 `until mkdir` 대기는 금지). 차례가 오면
  `SHOT_DISPLAY=1 python3 tools/pane_shots.py <iPhone UDID> <출력폴더> integration_test/review_shots_test.dart` (27컷) → JPG 로 줄여 `READY/shots/pl/` + `sheet_N.jpg` + `README.md` → 시뮬레이터 끄고 `wait_turn.sh pl done` → uk 에 한 줄.
- 정해 달라고 한 것(답 없음): 「jestem gorący」 장면을 12+ 에서 뺄지.

## ★ 지금 상태 (2026-11-28, 세션 닫음 — uk: 베트남어·일본어만 남기고 언어 세션 닫기). 다시 열면 `~/talkverse/CHANGES.md` 먼저
- **12-03 밤 마무리(NOTICES 「회화만 쓰고 빌드로 마무리」) — 끝, 대기.** 새 회화 목표 50편(L1 20 · L2 30) 다 쓰고 앱·서버 반영(rev 20), 빌드 12 https://apps.talkverse.uk/PIaqQ/938 , `~/talkverse/BUILD_DONE.tsv` 에 한 줄 넣음, 사용자 알림 2건 보냄, `flutter clean` 함. 메뉴 다시 옮기기·음성·뜻풀이 번역은 아래 줄에 적힌 자리에서 멈춘 그대로.
- **12-03 밤 MOSS 는 표시만(NOTICES 58b2f1a1)**: 만들 줄 795줄을 `~/talkverse/train/moss_pending/pl.tsv` 에 적음(L0 문장 220 · 새 회화 575, 전부 new) — 지금은 만들지 않는다. 앱은 녹음이 없는 줄을 기기 TTS 로 읽는다(`tts_service.dart` `_recorded` 가 없으면 `_speakWith`). 며칠 뒤 uk 가 모아 돌림.
- **12-03 밤 멈춤(uk 전달, 사용자 「지금 하던 작업 다 멈추고」) — 다음 지시 대기.** 멈춘 곳: **메뉴(화면 문구) Fable 다시 옮기기**(NOTICES e4801da1) — 643문구 + 틀 14, 끝난 언어 14개 `app/data/i18n/fable/<코드>.json`(en ja zh-Hant es fr de it pt nl vi id ms th hi, 저마다 자체 검사 통과), 돌다가 멈춘 것 fil·my(파일이 있어도 못 믿음 — 다시 돌린다), 안 한 것 kk km lo mn uz. **아직 앱 묶음에 안 넣음**(`pack_ui.py` 는 `tr/`·`part/` 를 읽는다 — fable/ 을 읽게 바꾸고 `extra.json` 손질분과 겹치는 것 정리 → `script_publish.py --publish` 해야 반영). 지침 `app/data/i18n/FABLE_NOTES.md`(담당이 헷갈린 뜻 모음), 입력 `todo_full.json`. 남은 손질: en·ja·es·zh-Hant·fr 의 「가까운 소리」 칸(todo 번호 99·101·104·105·106·108·109·110·331·340·341·342·366·367)을 대상 언어 소리로 맞추기(de 는 함) · 글자 소리 화면 「한글 표기 {0}」 은 번역 언어에서 한글이 그대로 보임(코드에서 숨겨야 함). 그 밖에 끝난 것: 안드로이드 **빌드 12** https://apps.talkverse.uk/PIaqQ/938 (새 회화 50편, PC 백업 함, 기기 확인·iOS 안 함) · 서버 원고 rev 20 · 진행률 페이지 다시 올림. uk 의 「화면 목록 올려」 대기 중이었음(`app/tool/usage_catalog.json` 232쪽).
- **12-03 밤 새 회화 50편 앱 반영(uk 전달 NOTICES 45f54f75 「넘어가라고 해」)**: `python3 app/tools/import_new_pl.py`(확정본 → `assets/data/dialogues/R1|R2/<주제>/r?_<주제>_n<번호>.json`, Alex → {name}, 독음·낱말 칩 자동) — L1 20편 · L2 30편, 520줄(여성 화자판 55). 리뷰에서 줄을 고치면 이 도구를 다시 돌린다. 무료 범위 다시 냄(L0 20/20 · L1 35/70 · L2 5/75 · L3 5/34 · L4 1/1), 화면 목록 232쪽(무료 88 · 이용권 144). 서버 커리큘럼 단계에는 안 넣음(운영 DB 쓰기는 사용자 말이 있어야). **글쓴이 표시(NOTICES da7bf34e)**: 편 파일 `written_by` — 옛 150편 x(초안은 Claude, 전편 Grok 다시 쓰기) · 새 50편 cg · L0 문장·언어감각·문법·단어 파일 c, 목록 M6 `~/talkverse/train/written_by/pl.tsv`. **학습셋은 공개 저장소라 추적에서 뺌**(`data/train/` .gitignore — 앞서 53812c5 에 올라간 것은 기록에 남아 있음, uk 에 알림). 안드로이드 **빌드 11** https://apps.talkverse.uk/PIaqQ/927 (화면 언어·무료 범위·L0·녹음 재생, 새 회화는 빌드 12 에).
- **12-03 OPI 메뉴 참고(ru 세션이 전함, 참고용 — pl 은 메뉴 자체가 사용자 결정 대기라 아직 안 만듦)**: 만드는 방법 `~/talkverse/ru/OPI_ru_전달.md`(실전연습 16주제 257문장 IM·IH·AL 자체 작성 · 주제별 낱말 485 · 상품 lang_<언어>_exam_1m/_3m/_1y 「프로+OPI」 · 첫 주제만 무료 · OPI 내용도 뜻풀이 번역에 · 보기마다 격별 꼴 + 과거형 성별 고르기 — 폴란드어에도 맞음). 사용자가 pl OPI 를 하라고 하면 이 파일부터.
- **12-03 젬마 바꿔쓰기 학습셋(uk 전달 NOTICES 172447bd)**: `data/train/paraphrase/pl.jsonl` 520줄(g 395 · gc 123 · d 2 · 버린 변형 605) + `PROMPT_pl.md`, 같은 파일을 M6 `~/talkverse/train/paraphrase/` 에 복사. 다시 만들기 `python3 app/tools/paraphrase_trainset_pl.py`. 앞으로 젬마를 돌리면 이 도구를 다시 돌려 쌓는다. 한계: 버린 사유는 고쳐 쓴 155줄만 기록(나머지는 「사유 기록 없음」), 제미나이로 고치기 전 문장은 반영 14줄 중 3줄만 남아 있어 나머지는 지적 글(`review_note`)만.
- **12-03 MOSS 음성 준비(uk 전달 NOTICES 1e2e3635)**: 대상은 **L0 220줄만**(207 + 여성 화자판 13 — 앞서 223 이라 한 것은 잘못 센 것) — 회화 150편은 본문이 바뀔 줄이라 뺌(uk). L0 Gemini 검수 끝(`app/data/review/l0check/`, 지적 19 · 반영 1 = s189 「Tak nie powinno być.」, s203 「Mama mnie zabije.」는 사용자 확인거리). **s203 은 사용자 「바꿔!」로 「Mama będzie zła.」(엄마가 화낼 거야)가 됨 → 다시 220줄**(서버 rev 18, 영어 뜻풀이 묶음도 고침; zabić 는 L0 문장에서 안 다뤄 L0 낱말 115/116). uk 의 「pl 지금 시작」(차례 맨 끝: en→ar→hu 예시→ja→ru→it→fr→tr→es→fa→pl)을 받은 뒤에만 PC 에서 생성, 끝나면 「GPU 끝 — 줄 수·시간·미달 n」. 녹음 재생 코드 넣음: `app/lib/services/recorded_audio.dart`(서버 `/art/pl/audio/manifest` 를 받아 **글자로** 찾음 — 문장이 같을 때만 녹음, 아니면 기기 음성; `TtsService.speak/speakAs` 가 먼저 물어봄; 파일은 기기에 안 받고 주소로 재생). 빌드·기기 확인 전.
- **12-03 화면 언어 22개(번역 끝 · 빌드·기기 확인 전, uk 전달 NOTICES c9ea6be2·11afb18e)**: 코드 `lib/core/ui_lang.dart`·`tr_text.dart`·`ui_lang_select_screen.dart`. ① 화면 문구 21개 언어 × 650문장 = `assets/data/i18n/<코드>.json`(서버 원고 rev 16) — 원고 `data/i18n/tr/`·`part/`, 손으로 넣는 것 `extra.json`(요일 약자 「월요일」… 키 · 주제 「일」 · 카드 방향 PL→EN), 도구 `tools/i18n/extract_ui.py → split_ui.py → pack_ui.py → tools/script_publish.py --publish`. 한 글자 문구는 묶음에서 뺀다(뜻이 겹침). ② 학습 자료 뜻풀이 5,821문장(`extract_content.py` → `data/i18n/content_src/`·`content_chunks/`) — **영어만 끝**(`content_tr/en/`, 서버 `script/pl/i18n_content/en.json` 5,796문장, `pack_content.py --upload`), 앱은 고른 언어 묶음만 받아 다음 화면부터 씀. 나머지 20개 언어 뜻풀이는 uk 지시 대기. 번역 에이전트는 haiku 동시 2개까지. 남은 흠: 카드 앞면 「한국어」 라벨이 번역 언어에서도 Korean, L0 조사 색칠은 번역 언어에서 색 없음, 번역은 원어민 검수 전.
- **12-03 새 회화 50편 저장 끝**(L1 20 · L2 30): 밑글 → 젬마 변형 → 고르기(`app/data/review/new/picks.tsv`) → Gemini 검수 두 번(1차 답 `check/pass1/`, 줄을 고친 뒤 2차 `check/`; 지적 59줄 · 반영 14줄, `check_log.tsv`) → 확정본 `app/data/review/new/final/`. 줄 출처 = 젬마 395 · 젬마+Claude 123 · 밑글 2(uk 지적으로 버린 변형을 고쳐 살림 — 사유 `repair_reasons.tsv`; 구간 밖 낱말·핵심 표현 빠짐은 버리지 않고 고친다). pl 크롬(M4 9249)·터널은 끔. 앱·서버 원고·리뷰 페이지·음성에는 아직 안 넣음(사용자 결정). 커버률 `python3 app/tools/coverage_new_pl.py`(L0 100% · L1 47% · L2 14% · L3 9%), 진행률 페이지에 표. 리뷰 페이지(옛 50편 그대로)는 `review_new_pl.py` 를 `final/` 로 돌려 다시 내야 함.
- **12-03 무료 범위**: 회화 편 파일의 `free`(도구 `app/tools/free_flags_pl.py`) — L0 전부 · L1 25/50 · L2·L3 다섯 편 · L4 1편. 잠금은 여는 화면(`LockedEpisodeScreen`), 정규과정·시험은 열 수 있는 편만. **빌드는 아직 안 함 — M6 디스크 여유 7.6GB(기준 30GB)**.
- **12-03 vi 일주일 체크리스트(`~/talkverse/vi/docs/WEEK_CHECKLIST_20261203.md`) 점검 — 사용자 지시(vi 창): 없는 것은 vi 구현을 베껴 빌드, 궁금한 것은 알림으로 계속 물음.**
  - 있음: 1-1 회화 원고(ScriptSync) · 1-2 언어감각 과정 · 1-6 커리큘럼 · 1-9 그림 목록 · 1-10 환불 기준(none_from) · 2-8 달성률·배지 · 2-10 결제 문구·환불 줄 · 2-11 열람 기록 v2 · 3-1 Alex·Stella(새 자료만, 옛 150편 대사는 그대로) · 3-2 언어교류앱 · 3-8 새 회화 방식 · 3-10 남·여판.
  - 12-03 넣음: 1-3 원고 올리기 대상에 `sentences/*.json`·`freq/*.json` 추가 + L0 문장을 ScriptSync 로 읽음(아직 **--publish 안 함** — 올리면 기준표 커밋) · 2-7 문장 말하기 건너뛰기 버튼.
  - **없음(할 일)**: 1-4 OPI 실전연습(메뉴 자체가 사용자 결정 대기) · 1-5 회화 주제 묶음 표 · 1-7 회화 음성 목록(pl 은 음성 파일이 없음 — 기기 TTS) · 1-8 언어감각 영상(pl 영상 없음) · 2-1 홈 정규과정 차례 · 2-2 L0A·L0B 구분 없애기(지금 화면은 L0A·L0B·L1·L2·L3) · 2-3 L0 과정(12문장 묶음 → 새 단어 → 문법 한 장 → 문장 → 플래시카드 → 말하기, 지도 핀) · 2-4 회화 앞 새 단어 · 2-5 문법 한 장 · 2-6 누적 단어 포함 · 2-9 무료 범위(L0 전부·L1 절반·L2~ 다섯 편) · 2-12 OPI 메뉴 · 2-13 부록 · 2-14 글자와 발음(글자 띠·조음도) · 3-4 절벽 낱말 단위 다섯 구간(모집단 사용자 결정 대기) · 3-5 회화 배치 도구 · 3-9 커버률 도구(임시 계산만 있음).
- **12-03 새 회화 방식 바뀜(uk 전달, NOTICES 5821c62c·3f9a82f5)**: Gemini 작성 멈춤 → Claude 밑글 → GB10 젬마 바꿔 말하기(줄마다 2개) → Claude 검토 → Gemini 검수 → 저장(커밋까지만, 앱·서버·리뷰 페이지·음성에는 아직 안 넣음). 먼저 Gemini 가 쓴 50편은 내렸고(git 기록), 새 요청문으로 받은 32편은 `app/data/review/new/gemini_v4/`(쓸지는 사용자 결정). 밑글 50편 = `app/data/review/new/draft/L1.md·L2a.md·L2b.md`(L1 20×8턴, L2 30×12턴, 핵심 표현·받아쓰기 줄 포함). 젬마 = `app/tools/gemma_para_pl.py` → `app/data/review/new/gemma/<편>.json`(한 편에 8분쯤, 50편이면 7~10시간; 있는 편은 건너뛰니 끊기면 다시 실행). **남은 순서**: ① 젬마 50편 끝나면 줄마다 변형 고르기(핵심 표현·구간 낱말이 남은 변형 우선, 통과한 변형이 없으면 밑글을 두고 표시) ② Gemini 검수(M4 9249 크롬, 한 편씩) ③ `app/data/review/new/final/` 저장·커밋 ④ 진행률 아티팩트에 구간별 커버률 표와 회화 편 수 ⑤ uk 에 「편 수 · 젬마 통과/버림 · Gemini 지적 수 · 저장 위치」「구간별 커버률 · 편 수 · 아티팩트 주소」. 밑글만의 커버률(L0 문장 포함, 임시 5,000 기준): L0 116/116 · L1 224/544(41%) · L2 65/438(15%) — 옛 150편은 아직 안 셈.
- **12-03 새 회화 요청문을 처음부터 다시 씀**(전자책 세션이 전한 사용자 지시: 따라 말하기 훈련 구성을 기준으로, 옛 요청문은 지움). `app/tools/gemini_write_pl.py` → `app/data/review/new/prompts/<L1|L2>-<번호>.txt` 50개(한 편에 하나, L1 20×8턴 · L2 30×12턴). 달라진 점: 상황 50개를 미리 정함(L1 만남·썸·일상 / L2 연애·친구·취미·학교·직장·가게·식당) · 문자 채팅이 아니라 입으로 주고받는 말 · 편마다 핵심 표현(L1 3·L2 4) · 끝에 「받아쓰기」 줄(턴 번호 둘). 참고 자료는 저장소 밖 `.local_tools/ref/`(이름·본문을 저장소에 쓰지 않는다). 시험 2편(L1-09·L2-07)은 `.local_tools/trial/` — 형식 정상. **아직 안 한 것**: 50편 다시 받기(먼저 쓴 50편 `out/`·리뷰 페이지를 갈아 치우게 되므로 사용자 확인 뒤) · `review_new_pl.py` 가 「받아쓰기」 줄을 읽게 하기 · 앱의 5단계(듣기→읽기→보고 따라 말하기→안 보고 따라 말하기→녹음) 화면.
- **출시국 43개국 — `~/talkverse/LAUNCH_COUNTRIES.md`**(12-02 확정, uk 전달 12-03). 첫 출시는 한국 1개국, 중국 본토 제외, 스토어 등록 때 이 43개국만, 인도는 현지 가격. **폴란드는 출시국이 아니다**(가르치는 언어와 출시국은 별개) — 스토어 설명문·등록 문서(`app/docs/store/`)에 폴란드를 판매 국가로 적지 않고, 나라 목록은 이 표대로. 앱 표시 언어 4종(한·영·일·중)은 그대로.
- **끝난 것**: 커리큘럼 §12(서버 `/api/curriculum/pl` rev 2) · 이용권(PAYWALL_SPEC, f36a6c4) · 회화 150편 모두 Grok 판 · Gemini 검수 146/146(지적 802, d33da44) · Grok 고침: ⑤ 31편 + 새 ⑤ 9편 + **공개 앞 65편 안 47편(65편 안 남은 고칠 편 0)** · 「데이팅앱」→「언어교류앱」(fb7dc47) · 서버 원고 rev 14.
- **멈춘 것(사용자 지시로, 풀리면 uk 가 CHANGES.md 에)**: Grok 전부 중지(11-26) · Gemini 는 베트남어만(11-25) · 단어 작업·단어 그림은 베트남어만(11-25) · 회화 장면 그림은 65편 것만.
- **다음 할 일(풀린 뒤)**: ① 65편 밖 57편 Gemini 지적 고침(출시 뒤, `app/data/review/grok/todo_left.txt` 에서 `todo_65.txt` 뺀 것, ⑤ 10편 포함) ② 언어교류앱 대사 후보 2줄 Grok 으로(`r2_friends_c6` 1턴 「Słuchaj, wreszcie mam matcha!」·12턴 「I co teraz? Już dałam serce Kubie.」) ③ Grok 다시 쓴 87편 Gemini 재검수 여부는 지시 없음.
- **백그라운드 작업**: 없음(음성·그림·빌드·Grok·Gemini 루프·예약 0, 크롬·터널 모두 꺼짐). `build/` 없음.
- **커밋 안 한 변경(일부러 둠)**: `app/data/review/grok/first.txt`(Grok 첫 메시지 임시 파일) · `app/ios/**/Package.resolved` 2개(빌드 때 바뀐 것, 확인 안 함) · `RELAY_from_hanja.md` · `app/data/review/gemini/list_rest.tsv`(임시 목록) · `app/data/review/scenes/rejected/`(버린 컷) · `data/review/art/cast_town_v1*`·`ref/`(한자 세션 그림) · `__pycache__`.
- **11-29 임시 파일 정리(uk 전달, 사용자)**: `app/android/.gradle`·`app/ios/Pods`·`app/.wrangler`·`__pycache__`(git 이 추적하는 `app/tools/grok/__pycache__` 2개는 되살림)·임시 목록 `list_rest.tsv`·세션 scratchpad 지움 — 약 15MB(`build/`·`.dart_tool/` 은 이미 없음). 남긴 것: Grok·publish 로그(68KB, 작업 기록), 커밋 안 한 작업물 전부(위 목록), git 기록. 지울 후보: `app/data/review/scenes/rejected/`(버린 컷, 사용자 확인 뒤).
- **12-01 VI_STANDARD(uk 전달)**: §1 절벽 L0A·L0B·L1·L2·L3(화면 글자만, `cliffLabel`·`kCliffNames`; 홈·내 정보의 R1 → L1) · §2 언어감각 S1~S10(`senseName`) · §3 무료 S5(묶음 rev 4, 앱 기본값 5, 결제 문구 S6 이상) **끝**. §5 해당 없음(기기 TTS). §6 해당 없음(맞춤 회화 숨김). **§4 열람 기록 끝**(`lib/usage_log.dart` 공유 v2 복사 · `services/usage.dart` · 내 정보 열람률 · 결제 화면 한 줄 · `app/tool/usage_catalog.json` 171쪽(무료 81·유료 90), 만들기 `python3 tools/usage_catalog_pl.py` — 편·회차·문법 스텝·무료 범위가 바뀌면 다시 내서 uk 에. 단어·글자(무료)는 기록 안 함). 언어감각 「다음 회」로 잠긴 급에 들어가지던 것도 막음. 서버 올리기는 uk, 실기기 확인 전. 회화–구간 어긋남 측정도 아직. 회화 이름은 왕초보~최상급/1~4단계라 R 글자 없음(그대로).
- **12-01 절벽구간 분석 아티팩트(uk 전달, 분석만 — 앱은 그대로)**: https://claude.ai/artifact/ETvjyoR25kLFPKJxbF2T1b · **끝 순위 82 · 116 · 660 · 1,912 · 2,349 · 2,939(기본형 5,000개 합 = 100%, pt 와 같은 분모 — pt 41·61·469·1,705·2,174·2,808)**. 말뭉치 전체를 100%로 놓으면 102·150·1,030·3,727·5,019·7,189(pt 54·82·835·3,857) — **분모에 따라 값이 크게 달라짐, 어느 분모로 할지는 uk·사용자 결정**. 회화 150편이 담은 구간 낱말 98.8/94.1/62.9/24.7/11.4/11.9%. 경과: 1판(36,079까지)은 어형이 기본형으로 안 묶여 틀림(사용자 「레마기준이 아니네」) → 2판 형태소 사전으로 묶음(이름·사전에 없는 것 5.0% 뺌) → 3판 분모를 5,000개로(사용자 「로망스어랑 그렇게 차이가 나면 안됨」). 표 `data/cliff/pl_lemma_levels_20261201.csv`(1만 위), 페이지 원본 `data/cliff/artifact/`, 도구 `.local_tools/build2.py`·`cover.py`(`TOP=5000`, venv 는 지움).
- **12-02 레벨의 뜻·회화 다시 쓰기(uk 전달)**: 전 언어 공통 규칙은 `~/talkverse/NOTICES.md` 「12-02 레벨의 뜻과 회화 다시 쓰기」. **소수언어(pl 포함)는 사용자가 「다시 정해준다」고 해 대기** — 회화 분류·새 회화 작성·앱 변경 시작하지 말 것. 사용자가 pl 창에서 직접 정하면 그쪽이 우선이고 uk 에 알림. 절벽구간 분석 값은 그대로.
- **12-02 vi 확정 방식(L2·L3 = 나머지의 30·60%, L4 = 그 뒤 1,200개)으로 낸 pl 값**(공지 ⑤대로 아티팩트에 한 벌 더 넣음): **L0 1~116 · L1 117~660 · L2 661~1,098 · L3 1,099~1,912 · L4 1,913~3,112 — 학습 범위 3,112 낱말**(기본형 5,000개 = 100%; vi 120·525·879·1,688·2,888). 사용자 확정 전 — 앱은 그대로.
- **12-02 L0 「자주 쓰는 문장」 게시(uk 전달, 사용자 「L0는 리뷰없이 바로 게시, 음성도 바로 반영」)**: 207문장·11일차, 메뉴 「기초」 맨 위. 화면 `app/lib/screens/l0_course_screen.dart`(하루 20문장 · 2일차부터 누적 복습 · 아는 문장만 체크 · 달성률·칭찬만), 자료 `app/assets/data/sentences/pl_l0_sentences.json`(= `data/review/l0/` 원본 tsv 에서, 여성 화자판 16문장), 무료, 열람 기록 `l0/day<일차>`(화면 목록 182쪽 다시 냄). L0 낱말 116/116. 음성 = 기기 TTS(추가 작업 없음). **그림은 그리지 않음 — 사용자가 이 창에서 직접 말할 때까지.** 원어민·Gemini·Grok 검수는 안 거침. 실기기 확인 전. 화면 문구의 영어·일본어·중국어 번역은 아직 없음(한국어로 보임).
- **12-02 소수언어 회화 계획 확정(uk 전달, 사용자 mn 창)**: 소수언어는 **L3 까지**, 새 회화 **L1 20편×8턴 · L2 30편×12턴**, 옛 회화는 거의 다 L3 로. **pl 구간은 사용자 확정 전** — 아티팩트에 「고를 안」 표: 모집단 2,000 → 87·401·626·1,006 / 3,000 → 101·513·828·1,363 / 5,000 → 116·660·1,098·1,912(L0·L1·L2·L3 끝). 사용자가 pl 창에서 고르면 ① 옛 회화 150편을 분류(거의 L3) ② 합친 페이지 「폴란드어 절벽구간과 진행률」 구성(L1 0/20 · L2 0/30)으로 다시 만들고 uk 에 알림. **새 회화 쓰기·앱 화면 변경은 아직 안 함**(누가 쓰는지 사용자 결정 대기).
- **12-02 L3 는 턴 수 제한 없이 도메인별(uk 전달, 사용자 mn 창)**: 옛 회화 150편의 도메인(임시 다섯 주제) = 여행 30(travel 19 + survival 11) · 생활 31 · 연애 30 · 친구·문화 40(friends 34 + culture 6) · 일·공부 19(work 13 + study 6). 묶음 이름·개수는 사용자 확정 전(「임시」). L1·L2 에 남길 편은 구간이 정해진 뒤 가름.
- **12-02 아티팩트를 vi 와 같은 구성으로(uk 전달, 사용자 「베트남어와 똑같은 형식으로」)**: 같은 주소 https://claude.ai/artifact/ETvjyoR25kLFPKJxbF2T1b = 「폴란드어 절벽구간과 진행률」. 만드는 법 `cd app && python3 tools/progress_pl.py` → `data/cliff/artifact/index.html` 을 같은 주소로 올림(스타일은 `~/talkverse/_shared/cliff_progress_sample_vi.html` 에서 읽음). 구간은 **임시 = 모집단 5,000**(L0 116 · L1 660 · L2 1,098 · L3 1,912) — 사용자가 고르면 도구의 `POP` 만 바꿔 다시 돌린다. 회화 낱말 맞추기는 `data/cliff/form_lemma_pl.json`(회화·L0 문장 어형 → 기본형; 회화가 바뀌면 `.local_tools/build2.py` 로 다시 만들어야 함). 제외 13개(욕설·성)는 도구의 `DROP`. 지금 값: L1 낱말 540 중 L0 문장에서 만나는 것 22, L3 낱말 811 중 회화 150편에 나오는 것 176.
- **12-02 크롬은 세션마다 자기 것만(uk 주의)**: M4 9226(`~/chrome-grok-vi`)과 그 터널은 베트남어 전용 — 쓰지도 끄지도 않는다. pl Gemini 도구는 기본 포트를 없애고 `GEMINI_CDP_PORT` 를 꼭 주게 고침(pl 전용 Gemini 포트는 아직 없음 — 필요해지면 uk 에 배정받고, 구글 로그인은 사용자가 그 크롬에 직접. 쿠키 복사 금지). 터널을 끌 때는 패턴 pkill 말고 내가 연 pid 만.
- **12-02 폴란드어 전용 크롬(사용자 pl 창 「폴란드어만을 위한 크롬 열어줄거야 크롬 띄우고 폴란드어는 바로 제미나이가 프롬프터 작성후 니가 검토」)**: M4 에 pl 크롬을 띄움 — 포트 **9249**, 프로필 `~/chrome-grok-pl`(pl 배정 포트·자기 프로필), Gemini 탭. **구글 로그인 대기**(사용자가 그 크롬에 직접, 쿠키 복사 금지 — 지금은 구글 로그인 화면). M6 터널 `ssh -fN -L 9249:127.0.0.1:9249 macmini4`(끌 때는 그 pid 만). 로그인되면: 새 회화(L1 20편×8턴 · L2 30편×12턴)를 Gemini 가 쓰고 Claude 가 검토 — 「프롬프터」가 회화 원고를 뜻하는지 사용자 확인 중, 구간(모집단)도 확정 필요. Gemini 도구는 `GEMINI_CDP_PORT=9249` 로. 다 쓰면 크롬을 끈다(사용자가 켜 두라고 하면 그대로).
- **12-02 pl 크롬 로그인 됨 → Gemini 쓰기 막힘(계정 등급)**: 사용자 「로긴완료」 뒤 9249 Gemini 로그인 확인. 요청문 10묶음(L1 4 · L2 6, 묶음당 5편) `app/data/review/new/prompts/`(만들기 `tools/gemini_write_pl.py`, 구간은 임시 5,000). 첫 묶음을 보냈으나 **이 구글 계정은 「심층 분석」을 고르면 유료 안내(월 29,000원)가 떠서 「자동」 모드만 됨** → 도구가 품질 규칙(자동·Lite 로는 보내지 않음)대로 거절(BADMODEL), 받은 편 0. 사용자 결정 대기: ① 유료 계정으로 그 크롬에 다시 로그인 ② 「자동」 모드로 진행(`gemini_send.py` 의 BADMODEL 줄을 풀어야 함). 크롬은 켜 둔 채(M4 9249), 터널 pid 는 M6 `ps` 로 확인해 그것만 끌 것. 새 회화 검토용 `.local_tools/f2l.pkl`(어형→기본형 전체, 저장소 밖) 만들어 둠.
- **12-02 사용자 「모두 ok 진행 GitHub 저장소만공개」**: 저장소 `talkverselab/talkverse-pl` **공개**로 바꿈(바꾸기 전 기록 전체 확인 — 서명 키·키 파일·API 키 없음, 말뭉치·분석기 이름 없음. 남아 있는 것: 내부망 IP 1개(HANDOFF·tts 도구, hu 공개 저장소에도 같은 줄), 지원 메일 주소). 공개 저장소 규칙(출처·저작권 원문 금지)은 `app/CLAUDE.md` §6. Gemini 새 회화는 「자동」 모드로 진행(`GEMINI_ALLOW_AUTO=1 GEMINI_NEED===`), 구간은 임시 5,000 그대로. 실행 `data/review/new/run.log`, 답 `data/review/new/out/`.
- **12-02 새 회화 50편 받음 + 리뷰 페이지**: Gemini(자동 모드, M4 9249) 10묶음 모두 첫 시도에 받음 — L1 20편(8턴)·L2 30편(12턴), 턴 수 모두 맞음. 답 `app/data/review/new/out/`. **리뷰 아티팩트 https://claude.ai/artifact/StaJeuQ4E3DvhEYEueiv7E** (slug d1a7ec5e-88db-49b3-b7ed-933e2766d9d5) — 만들기 `cd app && python3 tools/review_new_pl.py` → `data/review/new/page/index.html` 을 같은 slug 로 올림. 사용자 판정·메모는 아티팩트 db `memos/<편id>`(db_list 로 읽음). **학습자 이름 = John(존)** (사용자 「John으로 해」 — {name} 자리 표시를 쓰지 않음, 새 회화만; 옛 150편은 {name} 그대로). **Claude 검토는 아직** — `data/review/new/claude_review.json`(편id → title·scene 한국어, notes, fix)에 쓰면 페이지에 원문 줄 긋기 + 고친 줄로 보임. 볼 것: 제목·장면이 폴란드어인 편, 메모 칸 군말, 성별 꼴(L1-b1-5 2턴 kazałam → kazałem), 턴이 긴 L1 편. pl 크롬(M4 9249)은 켜 둔 채 — 더 쓸 일이 없으면 끌 것.
- **12-02 여성 화자판(사용자 「같은 내용으로 여성화자 버전도 만들어. 회화시 선택할 수 있게」)**: 새 회화는 편마다 **남성 화자판(John·존)과 여성 화자판(Stella·스텔라)** 두 벌. 여성판 = Gemini 가 준 여성판 줄(520턴 중 190줄) + 나머지는 남성판 그대로, 이름만 바꿈(Stella 는 사용자 지정 「여성화자 스텔라로 해」). 리뷰 페이지 위에서 바꿔 봄(`tools/review_new_pl.py` 의 `NAME`). 앱에는 이미 학습자 성별 칩과 `es_f` 가 있어 새 회화를 넣을 때 `es_f` 로 싣고 이름도 성별 따라 바꾸게 할 것(아직 앱 반영 전). **Claude 검토에서 볼 것**: Gemini 가 빠뜨린 성별 줄(B 가 John 을 가리키는 남성형이 여성판에 그대로 남은 곳), 말하는 사람이 B 인데 B 의 성을 바꿔 버린 곳.
- **12-02 새 회화 Claude 검토 끝(50편)**: `app/data/review/new/claude_review.json` — 고친 줄 52곳(성별 꼴 오류가 대부분: B 의 성을 잘못 쓴 줄, 여성판에 남성형이 남은 줄, 남·여판이 뒤바뀐 줄 / Gemini 작업 설명이 섞인 메모·여성판 칸 / 어색한 표현 / 12세 기준으로 맥주·살인마 농담 순화), 폴란드어로 온 제목·장면 10편 한국어화, L2_b6 은 B 줄이 한 칸 밀려 있어 파서가 바로잡음. 리뷰 페이지에 원문 줄 긋기 + 고친 줄로 반영. **사용자 원칙(12-02): 레벨별 낱말 폭을 벗어나는 것은 괜찮다 — 자연스러움이 더 중요** → 구간 밖 낱말은 고치지 않았고 요청문도 그렇게 바꿈. 남은 것: 사용자 판정·메모(아티팩트 db `memos`) → 앱에 넣기(`es_f` = 여성판, 이름 John/Stella). 동성 로맨스가 되는 판(남성판에서 B 가 남자, 여성판에서 B 가 여자인 편)은 편마다 표시만 하고 내용은 그대로 — 사용자 판단 대기.
- **12-02 새 회화 다시 씀(사용자 「L1이 상당히 어려워 보이는데」「유치해」「반전요소에 너무 집착」「심쿵포인트에 집중」「야릇한 느낌도 너무 없어」「랜덤 챗방 → 언어교류앱」)**: 요청문을 고쳐 50편 전부 다시 받음 — L1 은 한 턴 짧은 문장 하나(턴당 평균 4.4낱말, 앞 판 11.5), L2 는 7.5낱말(앞 판 13.7). 어른끼리의 은근한 플러팅·심쿵 중심, 억지 반전·소동극 금지, 12세 수위. L2_b2 는 뜻이 안 통하는 편이 많아 한 번 더 받음. 지금 판 = `app/data/review/new/out/`, 앞 판들 = `out_v1/`(1판 + 그때 검토)·`out_v2/`. **Claude 검토 71곳** `claude_review.json`(자동 모드라 B 의 성별 꼴 오류가 많음 — 이름과 성이 안 맞는 줄, 여성판 누락), 리뷰 페이지 갱신. 옛 판에 눌러 둔 판정 1건(L1-b1-1 통과)은 내용이 바뀌어 지움. Gemini 가 John 을 그대로 써서 파서가 {name} 자리로 되돌림.
- **12-02 에이전트 재검토(사용자 「에이전트로 한번 더 봐봐」)**: 별도 에이전트 둘이 고친 뒤의 남·여판 대사를 처음부터 다시 읽음(내가 무엇을 고쳤는지는 주지 않음, 입력 `app/data/review/new/final_for_review_A|B.txt`). 79건 지적 — 어색한 표현 54 · 문법 18 · 한국어 뜻 10 · 성별 꼴 8(두 여자 사이의 -łyśmy·obie 같은 것) · 12세 1(장면 「펍」→카페). 확인해 87줄을 더 고침(`claude_review.json` 합계 149줄), 리뷰 페이지 갱신. 버릴 편은 없음. 흐름이 약하다고 한 편: L2-b3-1(다시 쓰기 권함) · L1-b4-1 · L1-b4-3 · L2-b2-1. 반영 안 한 것: 「Ty/Twój」 대문자 통일(L1-b1 만 대문자 — 메시지에서 예의 표기라 그대로 둠).
- **12-02 진행률 페이지에 리뷰 진행률 + 링크(사용자)**: 「새 회화 리뷰 진행률」 구획(레벨별 쓴 편·Claude 검토·에이전트 재검토·고친 줄·사용자 리뷰·판정)과 리뷰 페이지 링크를 넣음. **진행률 아티팩트 새 주소 https://claude.ai/artifact/TPSwuq9V218anwWjPReJsv** (slug d5aff556-264d-4320-8184-52859bbdc2f5) — 세션 계정이 lab → jhaha 로 바뀌어 옛 주소(ETvjyoR25kLFPKJxbF2T1b, lab 계정)는 이 계정에서 못 고침(옛 페이지는 12-02 낮 내용 그대로 남아 있음). 사용자 판정 숫자는 리뷰 아티팩트 db `memos` 를 읽어 `app/data/review/new/memos.json`({편id: {verdict, memo}})에 적고 `tools/progress_pl.py` 를 다시 돌려 올려야 바뀜(지금 0/50). 리뷰 페이지에도 진행률 링크를 넣음.
- **12-02 저녁 uk 공지 2건(사용자가 uk 창에서 전 언어 확정)**: ① 진행률 페이지 「새 회화 리뷰 진행」 구역을 공통 형식으로(쓴 편/목표 · 사용자 리뷰 마친 편 · 앱에 넣은 편 + L0 줄 + 리뷰 링크). ② **학습자 이름 = Alex(남)·Stella(여), 출신 나라 언급 없음** — pl 창에서 정했던 John 은 이 공지로 Alex 로 맞춤(사용자가 pl 창에서 다시 John 이라고 하면 `tools/review_new_pl.py` 의 `NAME` 한 줄만 바꾸면 됨). 고친 것: L0 문장 s046 「Jestem z Korei」→「Nie jestem stąd.」(207문장·L0 낱말 116/116 그대로), 앱에서 이름이 비었을 때 `{name}` 자리 = Alex/Stella(`learner_prefs.dart`), 이름 입력 칸 예시, Gemini 요청문(외국인 학습자 Alex, 나라 언급 없음), 리뷰 페이지. 옛 회화 150편 대사와 홈의 「민수 & 카시아 이야기」(옛 이야기 제목)는 그대로. **Gemini 는 다음부터 한 편씩 요청**(지금 틀 `gemini_write_pl.py` 는 묶음 5편 — 다시 쓸 때 고칠 것).
- **사용자에게 물을 것**: Sign in with Apple(App ID `com.talkverse.pl`) 켜기 · ~~GitHub repo~~ → 11-29 사용자 지시로 만듦: https://github.com/talkverselab/talkverse-pl (비공개, main 푸시됨). APK 빌드 10 은 scratchpad 에서 지워져 PC 백업 못 함(Zealot https://apps.talkverse.uk/PIaqQ/626 에는 있음).

## 상태 표 (2026-11-03 01:45)
| 항목 | 상태 |
|---|---|
| 앱 생성(아랍어앱 복사, `com.talkverse.pl`, 「폴란드어유니버스」, 새 서명 키) | ✅ 2026-11-02 |
| ① 캐릭터 시트 | ✅ v4 사용자 통과 — `CHARACTERS.md`, `data/review/art/chars_pl_v4.jpg`, 그림 저장소 `chars/pl_sheet.jpg`(talkversehanja `8082287`) |
| ② UX/UI 시안 | ✅ pl-01 사용자 통과 — `data/review/uxui/sian_pl_01.md|.jpg`(시안 02 + 낱말 해부 시트 + 「나라면?」 성별 칩), 적용 전 태그 `pre-grok-uxui` |
| ③ 아이패드 빌드 | ✅ 코드 `817a10b`·`b23703d` — 두 화면·시안 02 리더·낱말 해부(7격 칩, 사전형 데이터는 준비 중)·성별 칩(-łem→-łam 규칙 치환)·그림 카드·성과·학습자 프로필. 아이패드 스크린샷 9장 넘침 0·예외 0(`integration_test/dialogue_pane_test.dart`, 시뮬레이터 `pl-shots iPad Air 11` 912018B3…, 끔) |
| Zealot | **빌드 8** https://apps.talkverse.uk/PIaqQ/415 (커밋 `7627943`·`836f85a`, 가격 확정 결제 시트 + 통합 앱 연결). PC 백업 완료 |
| TestFlight | 마지막 업로드 2611081703(문자와 발음). ⚠ **가격·통합 앱 연결판(빌드 8 과 같은 코드)은 iOS 미업로드** — 2026-11-09 M6 메모리 부족으로 빌드가 시스템에 의해 멈춤. 다음 세션 첫 일: `bash tools/ios_release.sh`. App ID Sign in with Apple 설정 남음 |
| Talkverse ID 로그인·평생 이용권 | ✅ 코드 — 유료 범위 미정이라 잠금 끔(`Entitlement.lockEnabled=false`) |
| 단어 그림 | ✅ `/art/pl/manifest` 1,040단어 공유 그림, 새 그림 117+음식 50 은 uk 대기열 |
| 회화 | **150편 Claude 초안(Opus, 2026-11-08)** — 레벨 0 20·1 50·2 45·3 34·4 1, 1,5xx턴, 감정 열·성별판·굴절 반복(inflect), 검사 오류 0. 다음: Grok 완전 재작성(11/10 뒤) → Gemini 감수 → DB 반영. 옛 L1.json 7편은 앱에 그대로 |
| 일본어앱 공통 변경 8건(2026-11-04, `LANG_APP_REPLICATE_PROMPT.md` §5-1) | ✅ 코드 `aa2ed77` — ① 말풍선 대신 그림 아래 대사 띠(재생 컷엔 없음) ② 카드 앞면 한국어 뜻 ③ 턴 `lemmas` + 레마 칩(단어장 있으면 뜻, 누르면 낱말 해부에 사전형) — 없는 65개 `data/review/write/missing_lemmas.csv` uk 세션에 보냄 ④ `ContentSync`·`SyncScreen`(단어 그림 562장(단어 항목 1,554개가 공유) + 장면 컷 0장, 장면 매니페스트 실패해도 진행) ⑤ `assets/data/version.json` db=3 ⑥ 이름 없으면 묻기(지금 데이터엔 `{name}` 없음 — 민수 고정) ⑦ `_f` 장면 컷 우선(코드만) / ⑧ 조연 시트·⑦ 여자판 컷 그림은 **Grok 대기라 안 함** |
| GitHub `talkverselab/talkverse-pl` | 없음 — 사용자 결정 대기 |

## 2026-11-22 밤 — 커리큘럼·Grok 판 빌드·장면 컷 10장
- 토크버스 커리큘럼 메뉴(uk 기준 문서 `~/talkverse/CURRICULUM_SPEC.md`): 일본어 기준 구현(ja ceb91c3)을 옮김 `b624adf`, 칩 줄 Wrap `54b16b3`. 저장 `pl_curriculum_v1`. 원고에 lemmas 가 없어 빈칸 문제는 띄어쓰기 낱말로. 사용자 결정 「넣어야지」 → 심사 빌드에 보임.
- AI 회화 작성(맞춤 회화): ja 화면·서비스를 옮김, 서버 `/api/script/pl`, `kCustomScriptLive=false` 라 숨김(켜는 것은 사용자 결정).
- Grok 판 단독 빌드(사용자 「제미나이 검수전 그록버전으로 빌드」): Zealot 빌드 10 https://apps.talkverse.uk/PIaqQ/626, TestFlight 2611222238. **APK PC 백업 아직**(PC D: 렌더로 바빠 미룸) → `D:\OneDrive\app project\polish_universe\` 에 올릴 것.
- 장면 컷 10장(R0 friends a1~a4·life a1~a3·love a1~a3): M4 크롬 9249(`~/chrome-grok-pl`, 쿠키 `grok_cookie_sync.py 9231 9249`), `GROK_HOST=m4` 로 첨부를 M4 /tmp/grok_att/pl 에. 2장(friends_a3 학습자 긴 머리·love_a3 팻말 글자)은 한 번씩 다시 그림(버린 것 `scenes/rejected/`, 저장소 밖). R2·D1 에 10장 올림. 크롬 끔.
- **보류(uk 22:5x, 사용자 「그록한도도 있기때문에 오바하지말고」)**: 대사 다시 쓰기 남은 43편(`app/data/review/grok/todo_rest.txt`)은 uk 「재개」 전까지 Grok 크롬 켜지 않음. Gemini 검수는 한도 풀린 뒤.

## 2026-11-22 Grok 134편 다시 쓰기(사용자 결정 「그록을 무조건 거치도록」, uk 전달) — PC 멈춤으로 중단
- 초안 134편 목록 `app/data/review/grok/todo134.txt`, 「빠른」 모드 방당 3편(`zsh tools/grok/grok_rooms.sh <id>…`, 이미 받은 편은 건너뜀). 15:43~17:56 **85편** 받아 그대로 반영(형식·화자·메모 표시 검사 통과), 서버 원고 rev 6. 남은 49편 = todo134 중 status `draft`(r2_travel_b1 부터).
- 19시쯤 사용자 「pc 작업은 잠시멈춤」(uk 전달) → 편 경계에서 멈춤. PC SSH 가 시간 초과라 PC 크롬 9249(`Grok-Chrome-pl-9249`)를 끄지 못했을 수 있음 — PC 가 돌아오면 Stop-ScheduledTask 먼저 확인. M6·M4 터널은 끔.
- 18:38 PC 재가동 뒤 재개 시도 → PC 크롬이 시작 단계에서 멈춤(pl·hu·kk·mn 모두 같은 증상, uk 추정 = 비정상 종료 뒤 D: 하드디스크 색인으로 밀림). r2_love_c6 rc=1 한 번, 크롬은 끔. **uk 가 「PC 크롬 풀림」을 보낼 때까지 켜지 말 것**(그 뒤 pl → hu → kk → mn 순). 남은 편 목록 `app/data/review/grok/todo_rest.txt`(49편). 이 재시도 때 프로필 폴더 이름 바꾸기를 시도했으나 접근 거부로 바뀌지 않았음(D:\chrome-grok-pl 그대로).
- 19:46 「PC 크롬 풀림」 뒤 재개 → 6편 더 받아 반영(누계 107/150, 서버 원고 rev 7). 대화방 페이지가 늦게 떠 `grok_text.py` 대기를 입력칸 90초·파일 칸 30초로 늘림. 20:20 쯤 PC 크롬 DevTools 가 다시 시간 초과 → 크롬 끄고 대기. 남은 43편 = `todo_rest.txt`.
- 다시 시작 = uk 의 PC 재개 전달 뒤: 크롬 규칙(메모리 chrome-usage-rule) → 쿠키 동기화 → `grok_rooms.sh $(남은 draft)` → `pl_grok_io.py apply` → `script_publish.py --publish`.
- 막힌 항목의 세션 판단(「막힌거 각자 판단대로 일단 완료」, uk 전달 11-22):
  - 장면 컷 10장 = 대사가 끝난 뒤 같은 크롬으로 R0 남자판 10편 컷 1장씩(`tools/grok/scene_cut.py` → `~/.venvs/img/bin/python tools/scene_upload.py`, 영어앱 도구를 옮김, 시트 `data/review/art/chars_pl_v4.jpg`). PC 멈춤이라 아직 0장.
  - 새로 쓴 편의 Gemini 검수 = 대사가 끝난 뒤 차례로, 지적된 편만 Grok 한 번 더.
  - iOS = 폴란드어 단독 앱 업로드는 하지 않고 통합 앱 심사(11-23, 22개 언어 전체)로 대신. App ID Sign in with Apple 은 사용자 몫.

## 2026-11-18 일본어앱 맞춤(일본어앱 세션 전달, 사용자 지시 「통합앱으로 iOS 심사」)
- 커밋 `b4918e3` — 앱이 회화 150편(R0 20·R1 50·R2 45·R3 34·R4 1, `dialogues/R*/주제/*.json`)을 읽는다(옛 L1.json 7편은 안 읽음). 여자판 `es_f`·`rd_f` 가 있으면 성별 칩·여자판 글. 장면 설명 「A」→ 이름.
- **서버 원고 받기** `lib/services/script_sync.dart`(R2 `talkverse-art/script/pl/`, 읽기 https://auth.talkverse.uk/art/script/pl/index.json) — embedInit 에서 켤 때마다 15초까지. 지금 **rev 2**. 원고를 고치면 `python3 tools/script_publish.py --publish` → `assets/data/script_rev.json` 커밋. 편 id·턴 번호 잠금 `tools/turn_lock.py`(`data/review/turn_lock_pl.json`).
- 언어감각 과정 L1~L10(격·인칭·과거 성별·장소·상·높임·명령·이유·조건·수, 급마다 외울 대화 10줄 + 참고) `assets/data/grammar/sense_course.json`·`sense_course_screen.dart`(영상 칸은 비어 「영상 준비 중」). 단어 퀴즈 `word_quiz_screen.dart`(3단계, 4지선다 10문제, 틀린 것 먼저). 새 의존성 `video_player`.
- 빌드: Zealot **빌드 9** https://apps.talkverse.uk/PIaqQ/495 (PC 백업), TestFlight **2611181437** 업로드. 폰 확인 아직.
- **2026-11-19 Grok 다시 쓰기 R0 12편 반영**(`0b68b74`, 서버 rev 5): Gemini 지적 10편(지적 첨부) + 화자 바뀌었던 `r0_life_a4`·`r0_life_c1`, 「빠른」 모드, PC 9249(끝나고 끔). 반영 = `python3 app/tools/grok/pl_grok_io.py apply "<메모>" <id>...`(Grok 답 그대로, 독음만 다시). 이제 R0 Grok 16편, R0 남은 초안 4편(`r0_love_a3 r0_love_c1 r0_love_c2 r0_love_c3`). 메모 칸 작성 표시는 `r2_love_b3` 1줄 지움(rev 4). 번들 음성 없음 → 다시 만들 음성 0편.
- ⚠ 회화: Grok 재작성 R0 14편 반영(`5b0b00e`, 받은 답 그대로, 서버 rev 3, status `grok`). 나머지 136편은 Claude 초안 — 다시 쓸지 사용자 결정 대기(uk 가 물음). 화자 뒤바뀐 `r0_life_a4`·`r0_life_c1` 은 다시 받을 것. 14편 Gemini 3.1 Pro 검수 끝(2026-11-19 00:24, `76f21e9`, 요약 `app/data/review/gemini/_summary_r0.md`) — 0개 4편, 고칠 후보 10편(Mi→Mnie·jest 누락·시제 등). 대사는 안 고침, Grok 에 다시 쓰게 할지 사용자 결정. 도구 `app/tools/gemini_prompts_pl.py`→`gemini_batch.py`(M4 Gemini 크롬(당시 9226 — 2026-12-02 부터 베트남어 전용, 쓰지 말 것), 한 번에 1건). Pro 하루 한도 있음(11-18 20:20 힌디어 65건 뒤 소진, 23:45 재설정 후 선택기가 Flash-Lite 로 남아 Pro 로 다시 고름).
- 심사 준비 기준 중 남은 것: 회화 그림(장면 컷) 10장 — 0장.

## 2026-11-10 정리 후 종료(사용자 지시 "m6 꽉찼네 … 세션 닫아줘")
- 지운 것: app/build·.dart_tool·android/.gradle(약 3.1GB, 다시 만들 수 있음 — 다음 빌드 전 `flutter pub get`). APK 빌드 8 은 Zealot·PC 백업됨.
- **자산 DB 올리기(uk 전달 11-10)**: 확인 결과 D1 `audio_lines` pl 3편 68줄은 이미 올라가 있고(로컬 음성도 이 3편뿐), 장면 컷 0장(만든 것 없음). 회화·문장은 D1 에 넣을 표가 없음(art_*·audio_lines·학습 기록 표뿐) — 어디에 올릴지(D1 새 표 / R2 JSON) uk·사용자 결정 대기. `art_words` pl 들어가 있는지는 디스크가 차서 확인 못 함 → 다음 세션 첫 확인.
- 지울 후보(프로젝트 밖이라 안 지움): `~/tts_work/pl`(8.5MB, 시험 음성 wav 원본 — 완성 mp4 는 R2 에 있음).

## 2026-11-09 추가(uk 전달, 사용자 재요청)
- **Grok 재작성 진행(2026-11-10 00:25 사용자 지시로 대기)**: PC 크롬 9249(작업 `Grok-Chrome-pl-9249`, 전문가) — 도구 `app/tools/grok/`(grok_rooms.sh = 방당 3편, 답 3분 제한), 결과 `app/data/review/grok/out/`. 받은 것 16편(R0 앞쪽), 다음 = 화자 뒤바뀜으로 다시 할 `r0_life_a4 r0_life_c1`(out_v1 로 옮기고) + R0 남은 `r0_love_a3 r0_love_c1 r0_love_c2 r0_love_c3` → R1~. 이어서 Gemini 검수 → JSON 반영(아직 도구 없음: out → es/es_f/ko/note/emotion, rd 는 rd_pl 로 다시). 재개 = M6 터널 `ssh -fN -L 9249:127.0.0.1:9249 pc` 후 `zsh app/tools/grok/grok_rooms.sh <id>...`.
- **Grok 은 PC 에서**(사용자 지시 11-09 "소수언어들에게 pc에서 그록 켜서 집필 그림 작업"): PC 크롬(포트 9244 예정, 프로필 `D:\chrome-grok-pl`)을 작업 스케줄러로 띄우려 했으나 자동 모드가 작업 등록을 차단(지속 실행 등록). PC 에는 아직 Grok 크롬이 하나도 없음. 사용자가 PC 크롬을 `--remote-debugging-port=9244 --remote-debugging-address=127.0.0.1 --user-data-dir=D:\chrome-grok-pl https://grok.com` 로 켜 주거나 작업 등록을 허락하면 → M4 `ssh -N -L 9244:127.0.0.1:9244 Administrator@100.127.143.37` 터널 + `grok_cookie_sync.py 9231 9244` → `~/talkverse-uk/docs/GROK_CHROME_PORTS.md` 에 등록 → **모델 전문가 확인**(사용자 지시 11-09: `ssh macmini4 /usr/bin/python3 ~/talkverse-uk/tools/grok_mode.py 9244`, 보기만은 `--check`) → 회차 작게, 채팅 한 줄.
- **Grok 프롬프트 최소화**(사용자 지시, uk 전달 11-09): 규칙은 문서에 한 번만 두고, 방 첫 메시지에서 "이후엔 파일 이름 한 줄만 보낸다"고 약속한 뒤 채팅은 한 줄만 보낸다. 그림이 처음과 달라지면 최초 통과 그림을 기준으로 삼는다(이미 만든 것은 그대로).
- **회화 감정 열**(사용자 지시): 회화를 만들 때 줄마다 음성을 고려한 감정 열을 넣는다(초안 150편에는 이미 있음 — Grok 재작성 때도 유지).
- **Grok 재개·한자 세션 대행 중단**(허브 공지 `~/logs/rc/RELAY_grok_20261109.md`): Grok 재작성은 이 세션이 직접 — 자기 크롬을 켜고 M4 에서 `ssh macmini4 /usr/bin/python3 ~/talkverse-uk/tools/grok_cookie_sync.py 9231 <자기 포트>`, 요청 도구는 `~/Hanja/tools/grok_req.py`·`grok_cdp.py` 복사. 한자 세션에 부탁하지 말 것, uk 의 Grok 방은 건드리지 말 것.
- 가격 확정(uk 커밋 a19f9a0, 상품 lang_pl_1m·3m·1y·life·all_1y·all_life) — 원격 저장소가 없어 push 못 함(로컬 main).
- 스토어 차별화 `app/docs/STORE_PRODUCTS.md`(지침 4.3: 설명 첫 줄·전용 도구·실측 숫자·심사 메모 문단·스크린샷 순서), 심사 메모 상품 ID 갱신.
- **통합 앱 연결**(`~/talkverse/talkverse-app/EMBED_GUIDE.md`): `lib/embed.dart`(embedInit·embedApp), `lib/core/embed_env.dart`(assetPath `packages/polish_universe/`, 기기 폴더 `pl/`), `lib/core/prefs.dart`(설정 키 `pl_` 접두, 단독 앱 옛 키 한 번 이전), 계정 clientId 통합=talkverse/단독=pl, 로그아웃은 tv_* 만, 결제 `Purchase.ownStream`·`onPurchaseUpdates`, 설정 맨 위 「다른 언어 배우기」(통합 앱일 때만). drift 2.33·drift_flutter 0.3·sqlite3_flutter_libs 0.6. 콜백 스킴 talkverse.pl://auth. 단독 앱 시뮬레이터 실행 확인.

## 다음 할 일(순서) — 2026-11-08 세션 종료 시점(사용자 지시로 굴절어 세션 종료)
0. **iOS 업로드**(빌드 8 과 같은 코드) — `bash tools/ios_release.sh`(11-09 메모리 부족으로 중단됨).
1. **회화 Grok 완전 재작성**(11/9 13:30 Grok 재개 뒤, 사용자 지시가 있으면): 150편 초안 `app/assets/data/dialogues/R0~R4/` → 편마다 Grok 「모든 줄 새로 쓰기」(공통 프롬프터 §12, 일본어앱 `tools/prompts/rewrite_grok*.md`) → **Gemini 3.1 Pro 감수**(`~/talkverse/GEMINI_REVIEW_GUIDE.md`, 도구는 `~/talkverse/vi/tools/` 복사, Chrome 포트 배정 먼저) → 검사기 `app/tools/check_dialogues.py --fix-rd` 오류 0 → 리뷰 페이지(`app/tools/review_html.py` → `data/review/REVIEW_pl.html` → uk 에 "REVIEW_pl 갱신").
2. **DB 반영**: 새 편 형식(R 폴더별 편 JSON)을 앱이 읽게 — 지금 앱은 `dialogues/L1.json`(옛 7편)만 읽는다. 레벨 0~4 화면·`version.json` db 번호(올리면 진행 기록 초기화 주의), 턴 `lemmas`(레마 분석기 venv 다시 만들어야 함, `.local_tools/add_lemmas.py`).
3. **전편 음성**: 재작성 확정 뒤 `app/tools/tts/plan_from_dialogue.py` → `run_all.py ~/tts_work/pl 12`(uk 의 "지금 시작" 뒤, PC 한 세션만). 시험 음성 3편은 옛 id(r1_survival_s1·r3_culture_a1) 로 남아 있음 — 전편 때 다시.
4. **그림**: 한자 세션이 PL-CAST-01 조연 시트를 받아 오면 사용자 전달 → `req_scene_ep1_f.md` 샘플 → `req_cast_school.md` → 여자판 24컷(HANDOFF 메모 ⑦⑧).
5. 사용자가 유료 범위를 정하면 `Entitlement.lockEnabled=true`·`freeEpisodes`. GitHub 저장소가 생기면 push(지금은 원격 없음 — 커밋만 로컬 main).
6. 다음 빌드 번호 Android 9 이상(Zealot 8 까지 사용), iOS 는 시각 기반 자동. 빌드할 때마다 Android·iOS 함께.

## 사용자 결정·작업 대기
- GitHub 저장소 생성 여부 · 유료 범위·가격 · App ID `com.talkverse.pl` Sign in with Apple capability(빌드 2611030137 에 applesignin 없음) · 인앱 상품 등록(`com.talkverse.pl.lifetime`, Play `lang_pl`). (App Store Connect 앱 레코드는 생겨서 업로드 성공.)

## 메모
- **빌드 수 세기**: `pgrep -f flutter_tools.snapshot` 은 다른 세션의 대기 명령까지 세어 서로 영원히 기다린다(2026-11-05 약 1시간). 실제 수 = `ps -axo args= | grep -c '^[^ ]*dartvm .*flutter_tools'`.
- **레마 도구는 저장소 밖** `.local_tools/add_lemmas.py`·`lemma_cliff.py`(.gitignore — 분석기 이름이 들어 있음; 실행 venv 는 스크래치에 있었는데 사라졌으니 다시 만들어야 함). `content_pl.py` 로 L1.json 을 다시 만들면 `add_lemmas.py` 도 다시 돌린다. DB 데이터를 바꾸면 `version.json` 의 db 번호를 올린다(올리면 진행 기록이 초기화됨 — `_seedTurns`).
- 회화 파이프라인(④): Grok 재작성 뒤 Gemini 검수도(`~/talkverse/ja/tools/prompts/review_gemini.md`, 결과 `data/review/<편id>_gemini.md`), 몇 편 해 보고 품질이 별로면 중단하고 한 줄 보고.
- 결정이 필요하면 PushNotification(한 줄 + 보기), 기다리는 동안 무관한 일은 계속.
- Grok 은 한자 세션 경유, **그림 요청만**(글 시안은 직접 씀), 결과 그림 이름은 직접 쓴 글과 겹치지 않게(`*_img.md`).
- M6 자원(사용자 지시 2026-11-03): 시뮬레이터는 자기 것 1대만, 쓴 뒤 바로 `xcrun simctl shutdown <UDID>`. 빌드(flutter·gradle·xcodebuild)는 M6 전체 동시 2~3개까지 — 시작 전 `pgrep -f flutter_tools.snapshot | wc -l` 이 3 이상이면 1분 간격으로 기다림. 과부하 공지 오면 즉시 멈춤.
- Grok·Gemini 직접 쓸 때(사용자 지시 2026-11-03): 로그인 원본 M4 `~/chrome-grok`, 쿠키 복사는 **M4 안에서만**(`~/chrome-grok-pl/Default/`), M4 에서 자기 포트(`GROK_CHROME_PORTS.md`)로 띄우고 M6 에선 `ssh -fN -L <로컬>:127.0.0.1:<포트> macmini4` 터널, 첨부는 M4 `/tmp/grok_att/pl/` 로 scp. 상세 `~/talkverse/GROK_M4_LOGIN.md`, 예 `~/talkverse/ko/tools/grok_base.py`. **미리 켜 두지 말 것**(사용자 지시 때만), 한 번에 한 작업·연 탭은 닫고·끝나면 Chrome 끄기. (그림 요청은 지금처럼 한자 세션 경유.)
- 회화 반전 비율(공통 원칙 §9, 2026-11-03): 카오스 30% 이상 · 심쿵 많이(연애·플러팅 편마다 한 줄, 여성 주도 편 더 많이) · 편마다 `twist_type`(chaos·slip·reveal·emotion·ignore) · 새 편은 왕초보·초급 위주 · 그림 = A·B 쌍 1컷(말풍선·글자 없음, `CHARACTERS.md` 시트 첨부). 지금 R1 7편은 twist 만 있고 twist_type 없음 — 회화 작업 때 붙인다.
- **소수언어 앱 범위(사용자 지시 2026-11-03)**: 폴란드어는 회화 **150편**, 레벨 **R1~R3 까지만**(R4 없음). 검수에 **Gemini 단계 포함**(Grok 재작성 → Gemini 검수, 사용자 지시 때만 Chrome 켜고 끝나면 닫기). 반전 비율은 150편 기준 — **카오스 45편 이상**, 심쿵·여성 주도 편 많이.
- **절벽(레마) 2026-11-03**: R1 ≤136 · R2 ≤218 · R3 ≤594 · R4 ≤1,939 (러시아어앱 방식, `app/docs/DIALOGUE_PL.md` §어휘 상한, `data/cliff/pl_lemma_top5000.csv`). talkverse.uk 세션에 숫자 보냄.
- **⑦⑧ 그림 진행(사용자 지시 2026-11-07 Grok 대기 해제)**: Grok 주간 한도로 **11/10 초기화까지 멈춤**(계정 전체). 한자 세션이 방 「talkverse UXUI pl」(project 9fec2e95)에 PL-CAST-01 을 올려 두었고, 11/10 뒤 재전송해 `data/review/art/cast_town_v1.jpg`·`_img.md` 로 저장하고 알려 준다(다시 요청하지 말 것). 그다음 순서: 사용자에게 시트 전달 → `req_scene_ep1_f.md`(여자판 1편 4컷 샘플) → 동네 시트 통과 뒤 `req_cast_school.md` → 샘플 통과 뒤 여자판 6편 24컷. 조연 8명은 pl 세션이 새로 정함(사용자 확인 전). 남자판 컷도 0장이고 회화 7편은 draft·남성판뿐 — 남자판을 같이 그릴지 사용자 결정 대기. 장면 컷을 직접 돌리려면 pl 포트가 `GROK_CHROME_PORTS.md` 에 없으니 먼저 배정받을 것.
- **Grok 대기(사용자 지시 2026-11-03, 2026-11-07 해제)**: 사용자가 따로 지시할 때까지 Grok 작업을 시작하지 않는다. M4 Grok 은 새 계정(원본 `~/chrome-grok`, 9222; 옛 계정은 11/9 까지 한도) — 새 계정엔 프로젝트·챗·GitHub 커넥터 없음(예전 방 「talkverse UXUI pl」 6be2a374 는 옛 계정). 시작할 때: ① 쿠키를 M4 안에서 `~/chrome-grok` 에서 다시 복사 ② 샘플 1~2개 먼저 시험 ③ 결과를 PushNotification 으로 사용자 통과 요청 ④ 통과 뒤 본작업.
- **Grok 요청문 작성법(사용자 지시 2026-11-03, 중국어앱 정리)**: `~/talkverse/GROK_PROMPT_GUIDE.md` — 전문가 모델·편마다 새 방·답은 30초 뒤 다시 받기 / 재작성 = 판정 말고 재작성 + 카오스·재미·심쿵을 맨 위 + "모든 줄 새로, 유지 금지" + 한 줄 출력 형식 고정 / 받은 재작성은 리뷰 후 반영(너무 깎음·부호 삭제·직원 반말·논리 깨짐·좋은 심쿵 줄 삭제 주의) / 컷 = 캐릭터 시트+시안 첨부, 조연 외모 고정, 글자 없는 간판, 컷마다 한 요청, 접촉 시트로 리뷰. 틀 = `~/talkverse/zh/tools/`(prompts/rewrite_grok.md·rewrite_request.py·scene_prompts.py·grok_*.py) 복사해 코드만 pl 로.

## 2026-11-07 메뉴·단어 개편(a805269)
- ja `docs/MENU_WORDS_2026-11-07.md` §1·§3~§6 반영(§2 글자 절벽은 ja/zh 전용). 절벽 단어 R5 2,000위 컷·20단어 단원·타일·회화 단어 버튼, 앱 소개, 메뉴 순서, 문장 레마 탭, 한글 독음 기본 숨김. 레마 기준은 러시아어앱과 같게 두기로 사용자 확인.
- ⚠ 새 화면은 위젯 테스트(320~1024 폭)만 통과, 시뮬레이터 화면으로는 못 봄 — `~/logs/rc/RELAY_xcode_20261107.md` 해결 뒤 `tools/pane_shots.py` 로 확인(특히 홈 기초·문법 줄의 타일 1칸).
- `--no-pub` 으로 release APK 를 빌드하면 integration_test 등록이 남아 컴파일 실패할 수 있음 — APK 는 pub 포함으로 빌드. 빌드 실패 시 zealot_push.sh 는 옛 APK 를 그대로 올리므로 성공 확인 뒤 실행.
- **회화 검수 순서(사용자 지시 2026-11-07)**: Claude 초안 → Grok 재작성(11/10 뒤) → Gemini 감수(`~/talkverse/GEMINI_REVIEW_GUIDE.md`). 레벨별 1편 제한 유지. 시험 음성은 uk 의 "지금 시작" 뒤(스페인어 다음), 본문이 바뀌면 그 턴은 다시 만든다.
- **회화 시험 음성(2026-11-07 22:02)**: 3편 68줄 약 211초, R2 `audio/pl/`·D1 `audio_lines` 올림. 받아쓰기 유사도 평균 0.975, 기준 미달 1조각(r3_culture_a1 13턴 남성 「Zenek?」 0.57 — 이름 한 단어라 받아쓰기가 약함, 귀로 확인 필요). 작업 폴더 `~/tts_work/pl`, 진행기 `tools/tts/run_all.py <폴더> 3`. 리뷰 https://talkverse.uk/talkverse/review/pl/ . 앱 쪽 음성 재생(content_sync·dialogue_audio)은 아직 안 넣음 — 회화가 앱에 들어갈 때 함께.
- **회화 150편 초안(2026-11-08)**: 작성 지침 `app/tools/prompts/dialogue_pl.md`, 계획표 `app/data/dialogue_plan_pl.csv`, 규칙 `app/docs/DIALOGUE_RULES_pl.md`·문법 배치 `app/docs/GRAMMAR_LEVELS_pl.md`(★ 사용자 결정 대기 Q1~Q4 + 앞선 4건). 검사기 `app/tools/check_dialogues.py`(레벨 0~2 숨은 복수·감정·inflect·표현 노출). 표현 풀 `app/data/expressions/top_expressions_pl.csv`. 리뷰 https://talkverse.uk/talkverse/review/pl/ . 앱에는 아직 안 들어감(하위 폴더는 pubspec 자산 밖) — DB 반영 때 L1.json 형식 변환·앱 레벨 화면 필요. 음성은 3편 시험분만(옛 id), 전편 음성은 Grok·Gemini 뒤.
- **문자와 발음(2026-11-08, 공통 프롬프터 §5-3)**: `lib/screens/alphabet_screen.dart`·`lib/widgets/letter_sound_sheet.dart`·`lib/services/pl_phonetics.dart`(44글자 자료)·`lib/widgets/vowel_compare_chart.dart`. 조음 그림 `assets/images/ipa/places_of_articulation.png` 은 임시(출처 표기 없음 — 출시 전 uk 공용 Grok 그림으로 교체). 시뮬레이터 캡처 14~16 확인.

## 2026-11-23 저녁 — Gemini 146/146 끝(d33da44), Grok 반영 순서
- 지적 802(① 61 · ② 352 · ③ 86 · ④ 233 · ⑤ 70). 요약 `app/data/review/gemini/_summary_all.md`.
- Grok 초기화(11-24 13:32) 뒤 uk 의 「pl Grok 차례」를 받고 시작. 순서(uk 지시): ① `data/review/grok/todo_five2.txt`(새 23편 중 ⑤ 있는 19편·30건) → ② `todo_gemfix.txt` 에서 `todo_five.txt`(이미 반영 11d7f7c)·`todo_five2.txt` 를 뺀 나머지 94편. 끝나면 publish·커밋·uk 「Grok 끝」.
- 남은 사용자 결정: Sign in with Apple(`com.talkverse.pl`), GitHub repo 생성 여부. APK 빌드 10 의 PC 백업도 아직.
- **11-23 21:2x Grok 진행(uk 「pl Grok 차례」, 사용자 「그록 작업 지금해」)**: 새 ⑤ 19편 중 9편 받아 반영(서버 원고 rev 12), 21:37 `r3_work_b3` 에서 Grok 한도(LIMIT) → 멈춤, PC 크롬 9249·터널 끔. **이어서 할 것 = `app/data/review/grok/todo_left.txt`**(앞 10편 = 남은 ⑤, 뒤 94편 = 나머지 지적; out_v2 에 옛 답, src 는 내보내 둠) — 11-24 13:32 초기화 뒤 `pl_start.ps1` → 터널·쿠키 → `zsh tools/grok/grok_rooms.sh $(cat data/review/grok/todo_left.txt)` → `pl_grok_io.py apply` → `script_publish.py --publish`.
- **11-24 13:4x Grok 회화 고침 멈춤(uk 정정 — 사용자 「단어부터 진행」, Grok 은 단어 그림 먼저)**: 13:44 `r3_work_b3` 한 번 rc=1(받은 편 0) 뒤 멈춤, PC 크롬 9249·터널 끔. 남은 위치 그대로 `todo_left.txt` 104편(앞 10편 ⑤). 다시 시작은 uk 「pl Grok 차례」 뒤, **그때도 「공개 65편 안만」**(사용자 「65개 채웠으면 추가로 진행하진 말고」) — pl 은 앱·커리큘럼에 150편 전부 들어 있어 65편 범위를 uk 에 물어 둠.
- **11-24 범위 확정(uk 전달, 사용자 「회화 65편까지만」)**: Grok 고침은 커리큘럼 순서 앞 65편(`r0_friends_a1` ~ `r1_travel_a1`, 1단계 앞쪽)만. **그 안에 남은 고칠 편 47편 = `app/data/review/grok/todo_65.txt`**(남은 ⑤ 10편은 모두 3단계라 65편 밖). 65편 밖 85편의 지적은 출시 뒤로(앱에서 빼지 않음), 새 회화 만들지 않음. 다시 시작 = uk 「pl Grok 차례」(단어 그림 뒤) → `zsh tools/grok/grok_rooms.sh $(cat data/review/grok/todo_65.txt)`. 단어 그림은 uk 레인.
- **11-24 20:4x 「pl Grok 차례」(단어 그림 조건 없어짐) → Grok 로그인 없음으로 시작 못 함, 받은 편 0**: PC 는 D: 가 크게 밀려(디스크 사용률 600~2600%) 안 켬 → M4 9249(`~/chrome-grok-pl`)를 켰으나 쿠키 원본 M4 9231 에 Grok 로그인 쿠키(sso) 없음, pl 탭에도 「로그인」 단추. 크롬·터널 끔. 로그인되면 `grok_cookie_sync.py 9231 9249` → 로그인 확인 → `GROK_HOST=m4 zsh tools/grok/grok_rooms.sh $(cat data/review/grok/todo_65.txt)`(47편 그대로).
- **11-24 23:20~11-25 00:3x Grok 47편 끝(「9231 로그인 됨」 뒤, M4 9249 — PC 는 D: 밀려 안 씀)**: 커리큘럼 앞 65편 안 47편 모두 받아 반영(실패·한도 0, 검사 오류 0), 서버 원고 rev 13. 크롬·터널 끔. **앞 65편 안에 남은 고칠 편 0.** 65편 밖 57편(`todo_left.txt` 에서 `todo_65.txt` 를 뺀 것, ⑤ 10편 포함)은 출시 뒤. 새 회화 만들지 않음.
- **11-25 아침(uk 전달, 사용자)**: 회화 장면 그림은 공개 앞 65편 것만. 65편 밖 장면 그림은 단어 그림이 끝날 때까지 그리지도 발주하지도 않음. (pl 은 지금 그리는 장면 그림 없음 — 지금까지 그린 10장은 모두 R0 = 65편 안.)
- **11-25 낮(uk 전달, 사용자 「제미나이는 현재 베트남어 말고는 못쓰게해」)**: Gemini 검수 요청·창 열기 금지(M4 9226 은 베트남어 전용 — pl 은 쓰지도 끄지도 않는다) — 풀리면 uk 가 알림. pl 이 Gemini 를 기다리는 일은 없음(146편 검수 끝). 참고: Grok 이 다시 쓴 87편(⑤ 31 + 새 ⑤ 9 + 앞 65편 안 47)의 재검수는 지시받은 적 없어 하지 않았음.
- **11-25 낮(uk 전달, 사용자)**: 첫 출시 언어가 일본어 → **베트남어**(통합 앱). 단어 목록 새로 쓰기·늘리기, 단어 그림 요청은 베트남어 말고 멈춤 — 풀리면 uk 가 알림. pl 은 진행 중인 단어 작업 없음(멈춘 것 없음).
- **11-25 낮(uk 전달, 사용자 「그록도 짐프리 문법 베트남어 그리고 니꺼 빼고는 다 꺼」)**: pl 은 Grok 사용 금지(크롬 켜지 말 것, 언어별 자리 배정 없음) — 풀리면 uk 가 알림. pl Grok 크롬은 M4·PC 모두 꺼져 있음. 밀린 Grok 일 = 65편 밖 57편(원래 출시 뒤).
- **11-25 낮 「데이팅앱」→「언어교류앱」(uk 전달, 사용자 — 12세 등급)**: 앱·서버 원고 한국어 2곳(scene: `r1_love_c2`·`r2_friends_c6`) + 작성 지침 `tools/prompts/dialogue_pl.md` 1곳 바꿈, 서버 원고 rev 14. 화면 글자·제목·ko·note·커리큘럼에는 없었음. 대사는 안 고침 — Grok 이 켜지면 볼 후보 2줄(uk 에 보냄): `r2_friends_c6` 1턴 「Słuchaj, wreszcie mam matcha!」, 12턴 「I co teraz? Już dałam serce Kubie.」. 작업 기록(data/review 의 옛 답·검수 글)은 그대로 둠.
- **11-26(uk 전달, 사용자 「모든세션전달 그록 작업 중지」)**: Grok 작업 전부 중지 — 다시 시작은 사용자가 말할 때만. pl 은 이미 멈춰 있음(크롬·루프·대기열·예약 없음).

## 12-08 저녁 — 찍기 전 공통 지적 반영, 빌드 15
- 고친 것은 `~/talkverse/READY/pl.md` 「반영 2」에 적음(나=I, 레벨 L 표시, 이용권 혜택 문구, 내려받기 문구, 뜻풀이 10줄). 커밋 39575c1, 빌드 15 https://apps.talkverse.uk/PIaqQ/1050 , 서버 원고 rev 25, 뜻풀이 묶음 21개 다시 올림.
- **남은 것 = 화면 찍기.** 줄 대기는 백그라운드 `~/talkverse/READY/shots/wait_turn.sh pl`(세션이 바뀌면 다시 돌린다). 차례가 오면:
  `cd app && SHOT_DISPLAY=1 python3 tools/pane_shots.py F31F852B-262C-4F8C-9AF6-801243D48582 <출력폴더> integration_test/review_shots_test.dart`
  → JPG(1600px 이하)로 `~/talkverse/READY/shots/pl/` + sheet_N.jpg + README.md → 시뮬레이터 끄기(`.lock/owner` 가 pl 일 때만) → `wait_turn.sh pl done` → uk 에 한 줄.
- 실기기 확인은 아직 못 함(빌드 15 설치 후 영어 화면 낱말 목록에서 ja = I 확인).

## 2026-12-08 밤 — 화면 리뷰 1차 반영(빌드 16), 2차 컷 대기
- 1차 컷 36장 `~/talkverse/READY/shots/pl/`(빌드 15) → uk REVIEW.md 6가지 + 공지(20:20·22:40·22:50) 반영: 커밋 4acb62b·e21db3d, 빌드 16, 서버 원고 rev 26, 뜻풀이 묶음 21개 다시 올림. 내용은 `READY/pl.md` 「반영 3」.
- 남은 것: 시뮬레이터 차례(`wait_turn.sh pl` 대기 중)가 오면 2차 컷 → 같은 폴더에 덮어쓰기(모음판에 컷 번호) → 시뮬레이터 끄고 `wait_turn.sh pl done` → uk 에 한 줄. iPhone Duo 는 꺼져 있으면 먼저 켜야 한다(`xcrun simctl boot`), 변환은 `/usr/bin/python3`(PIL 있음).
- 장면 설명 다시 옮긴 작업 파일 `app/data/i18n/scene_you/`(커밋 안 함, 지워도 됨).

## 2026-12-08 23:35 — 화면 리뷰 2차 컷 끝(빌드 17)
- 2차 컷 41장 + 번호 붙인 모음판 4장 + README 를 `~/talkverse/READY/shots/pl/` 에 덮어씀. 시뮬레이터는 끄고 줄에서 빠짐.
- 찍다가 나온 것 고침(커밋 b7b455e, 빌드 17, 서버 원고 rev 27): 영어 진행 탭 카드 넘침, 줄거리의 `{name}`, L1 편 제목 7개 번역(`data/i18n/extra.json`), 한글 근사 표기는 한국어 화면에서만.
- 남은 것: 첫 실행 내려받기 화면은 시뮬레이터에 그림이 다 있어 안 찍힘(20a = 20b). 영어 「First meeting」/「First Meeting」 대소문자 맞추기. uk 가 리뷰를 더 쓰면 고침 → 새 빌드 → 다시 찍기. 실제 기기 확인은 아직.

## 2026-12-09 새벽 — uk 화면 통과, 작은 것 넷 반영(빌드 18)
- uk 2차 리뷰 = 화면 통과. 작은 것 넷 반영(커밋 3bebfc1): 이용권 혜택에서 문법 줄은 무료 한도 위에 내용이 있을 때만 + 무료 범위 한 줄, 언어감각 「S1」→「1단계」, 화면의 「L1」 표기 빼기, 낱말 뜻 동음이의어.
- 동음이의어: 한국어 뜻이 같은 다른 낱말은 `data/i18n/word_fix.json`(「낱말|뜻」 열쇠, 20개 × 21언어)로 따로 싣는다 — `pack_content.py` 가 묶음 c 에 넣고 앱은 `UiLang.trWord(뜻, 낱말)`. 짧은 뜻 1081줄을 영어 기준으로 대조해 40곳 고침(대조표·지적 `data/i18n/hom_check/`, 커밋 안 함). 묶음 21개 다시 올림.
- 남은 것: 「(접미) 그」(owi) 뜻은 영어만 고침. 실제 기기 확인은 아직. 빌드 18 화면은 찍지 않음(uk: 다시 찍지 않아도 됨).
- 12-09 uk 정정: 언어감각 이름은 S1~S10 이 기준(VI_STANDARD §2). 목록 머리를 S 로 되돌리고 이용권 줄을 「언어감각 익히기 S6부터」「…언어감각 S5까지」로 맞춤 — **코드만 커밋, 빌드는 다음 빌드에 같이**(uk: 급하지 않음). 빌드 18 은 아직 「1단계」로 나온다.
- 12-21 21:25 문법 세션(3090 MOSS, 사용자 「모두 진행해」 12-21): 필수 회화 5/5편 음성 만들어 서버에 올림(후처리 2단계). 작업 폴더 ~/tts_work/_moss3090_1221/pl
- 12-21 21:46 문법 세션(2060 VoxCPM2, 사용자 「모두 진행해」 12-21): 음성 없던 옛 회화 149편 음성 만들어 서버에 올림(run_1213 과 같은 목소리·배역, 지금 원고로 계획 149편 다시 만듦, 후처리 2단계). 받아쓰기 검사가 숫자를 읽기로 견주게 함(tools/tts/numread.py). 마지막 QA 나쁨 2조각(가장 나은 판 씀). 작업 폴더 ~/tts_work/pl/run_1221
