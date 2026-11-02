# HANDOFF — talkverse-pl (폴란드어유니버스)

_전체 다시 씀 2026-11-03. 공통 절차 = `~/talkverse/LANG_APP_REPLICATE_PROMPT.md`(①캐릭터 → ②UX/UI → ③아이패드 빌드 → ④회화는 사용자 지시 뒤). 앱 규칙 = `app/CLAUDE.md`._

## 상태 표
| 항목 | 상태 |
|---|---|
| 앱 생성(아랍어앱 복사, `com.talkverse.pl`, 「폴란드어유니버스」, 새 서명 키) | ✅ 2026-11-02 |
| Zealot | 빌드 1 https://apps.talkverse.uk/PIaqQ/172 (로그인·결제·두 화면 넣은 뒤 판은 아직 안 올림) |
| iOS | export ✅(빌드 2611020143, IPA PC 백업) · 업로드 ❌ `missingApp` — **App Store Connect 앱 레코드 필요(사용자)** |
| Talkverse ID 로그인·평생 이용권 | ✅ 코드 `78182fe` — 유료 범위 미정이라 잠금 끔(`Entitlement.lockEnabled=false`) |
| 일본어앱 구조 복제(두 화면·시안 02 리더·그림 카드·성과·학습자 프로필) | ✅ 코드 `8109b14` — 아이패드 스크린샷 미확인(M6 과부하로 시뮬레이터 못 켬) |
| ① 캐릭터 시트 | v1 → v2(올라 여성·마레크 키) → **v3 Grok 대기**(바지·신발 다양화, 올라 색감) — `data/review/art/req_chars_pl_v3.md`, 결과 `chars_pl_v3.jpg`·`chars_pl_v3_img.md` |
| ② UX/UI 시안 | 미착수(캐릭터 통과 뒤; 글은 직접, 그림만 한자 세션) |
| 단어 그림 리스트 | ✅ talkversehanja `c01a557` `talkverse_art/words/pl.csv`(2,405)·`pl_food.csv`(50) → `/art/pl/manifest` 1,040단어 공유 그림 연결, 새 그림 117+음식 50 은 uk 대기열 |
| 회화 | R1 7편 56턴(자체 제작, draft) — **작성 금지 중**(사용자 지시 뒤 재개) |
| GitHub `talkverselab/talkverse-pl` | 없음 — **사용자 결정 대기** |

## 다음 할 일(순서)
1. 캐릭터 v3 받기 → 사용자에게 보내 통과 받기 → 통과본을 `CHARACTERS.md`(인물·옷) + talkversehanja `chars/pl_sheet.jpg` 로 올리고 uk 세션에 경로 한 줄.
2. ② UX/UI 시안: 요청문 직접 작성(`data/review/uxui/`, 기본 = 일본어앱 시안 02 + 폴란드어 강점 칸 1~2개 — 격 변화·동사 상(相)·성별 과거형 등) → 그림 1장만 한자 세션 → 사용자 통과.
3. ③ 통과된 UX 적용 → 아이패드 스크린샷(자기 시뮬레이터 1대, `tools/pane_shots.py`, 넘침 0) → `flutter build apk --release --build-number=3`(빌드 2는 코드 이식 도중 만들어져 버림) → Zealot → `tools/ios_release.sh`.
4. TestFlight 업로드까지 끝나면 M6 세션에 "폴란드어앱 세션 닫아 달라" 요청(사용자 지시 2026-11-03) — 그 전에 이 문서 갱신.

## 사용자 결정·작업 대기
- GitHub 저장소 생성 여부 · 유료 범위·가격 · App Store Connect 앱 레코드(번들 `com.talkverse.pl`) · App ID Sign in with Apple capability · 인앱 상품 등록(`com.talkverse.pl.lifetime`, Play `lang_pl`).

## 메모
- 회화 파이프라인(④): Grok 재작성 뒤 Gemini 검수도(`~/talkverse/ja/tools/prompts/review_gemini.md`, 결과 `data/review/<편id>_gemini.md`), 몇 편 해 보고 품질이 별로면 중단하고 한 줄 보고.
- 결정이 필요하면 PushNotification(한 줄 + 보기), 기다리는 동안 무관한 일은 계속.
- Grok 은 한자 세션 경유, **그림 요청만**(글 시안은 직접 씀), 결과 그림 이름은 직접 쓴 글과 겹치지 않게(`*_img.md`).
- M6 자원(사용자 지시 2026-11-03): 시뮬레이터는 자기 것 1대만, 쓴 뒤 바로 `xcrun simctl shutdown <UDID>`. 빌드(flutter·gradle·xcodebuild)는 M6 전체 동시 2~3개까지 — 시작 전 `pgrep -f flutter_tools.snapshot | wc -l` 이 3 이상이면 1분 간격으로 기다림. 과부하 공지 오면 즉시 멈춤.
