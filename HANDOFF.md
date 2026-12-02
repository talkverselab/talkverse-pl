# HANDOFF — talkverse-pl (폴란드어유니버스)

_전체 다시 씀 2026-11-03, 상태 표 2026-11-06 갱신. 공통 절차 = `~/talkverse/LANG_APP_REPLICATE_PROMPT.md`(①캐릭터 → ②UX/UI → ③아이패드 빌드 → ④회화는 사용자 지시 뒤). 앱 규칙 = `app/CLAUDE.md`._


## ★ 지금 상태 (2026-11-28, 세션 닫음 — uk: 베트남어·일본어만 남기고 언어 세션 닫기). 다시 열면 `~/talkverse/CHANGES.md` 먼저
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
