# CLAUDE.md — talkverselab/talkverse-pl (폴란드어유니버스)

이 폴더에서 작업하는 모든 세션이 먼저 읽는 규칙. **빌드·배포를 건드리기 전에 반드시 확인할 것.**
2026-11-02 아랍어앱(`~/talkverse/ar`, es형 템플릿)을 복사해 만들었다(절차 `~/talkverse/_hub/HANDOFF_new_lang_app_from_ar.md`) — 화면·DB·기능은 de·es·fr·ar·my 등과 같다.

## 1. 서명 (가장 자주 사고 나는 곳)

- **자체 release 키**(2026-11-02 새로 만듦): `android/app/signing-key.jks`(alias `polish`) + `android/key.properties` — 둘 다 gitignore, **커밋 금지**. 키 비밀번호 = 스토어 비밀번호(PKCS12).
- 인증서 SHA-1 `1D:3C:DB:8C:E6:ED:D4:AA:46:A4:84:1F:FA:4F:08:83:7F:0C:D1:0E`, SHA-256 `1E:DF:F5:E4:…:7E:8F:91:8D`.
- 백업 = Doppler `keys/prd` 의 `SIGNKEY_TALKVERSE_PL_ANDROID_APP_SIGNING_KEY_JKS`·`SIGNKEY_TALKVERSE_PL_ANDROID_KEY_PROPERTIES`(base64, `SIGNKEY_INDEX` 에 경로) + PC `D:\keys\talkverse-pl\`. 다른 맥에서는 이 둘을 복원해 같은 경로에 둔다.
- `build.gradle.kts` 는 `key.properties` 가 있을 때만 release 를 서명한다(없으면 debug 키 → 폰에 덮어 설치 안 됨).
- **새 키스토어를 만들지 말 것.** 서명이 바뀌면 폰에서 앱을 지워야 하고 학습 기록이 사라진다. `~/.android/debug.keystore` 를 쓰는 다른 언어앱 안내를 이 앱에 따라 하지 말 것.
- CI(`.github/workflows/release.yml`)는 리포 시크릿 `KEYSTORE_BASE64`·`KEYSTORE_PASSWORD`·`KEY_PASSWORD`·`KEY_ALIAS`(=`polish`)로 같은 키를 복원한다 — 저장소를 만들면 사용자가 등록(값은 Doppler 에서).
- 설치 실패 `INSTALL_FAILED_UPDATE_INCOMPATIBLE` → 앱을 지우지 말고 `apksigner verify --print-certs <apk> | grep SHA-1` 로 서명부터 확인(`1d3cdb8ce6edd4aa46a4841ffa4f08837f0cd10e` 여야 한다).

## 2. 이름·ID

- pubspec `name: polish_universe`, 표시 이름 「폴란드어유니버스」(`android:label`, `CFBundleDisplayName`).
- Android `applicationId = com.talkverse.pl`(namespace 는 템플릿 공용 `com.talkverse.app`), iOS 번들 ID `com.talkverse.pl`(RunnerTests `com.talkverse.pl.RunnerTests`), 팀 `QP8QRMA9CC`.
- Drift DB 이름 `polish_universe`. 대상어 칸 이름은 템플릿 그대로 `es`(회화)·`tx`(단어)·`tl`(표현) — "대상어"로 읽는다.
- TTS/음성 인식 로캘 `pl-PL`(`lib/services/tts_service.dart`). 번들 음성 파일 없음(`audio_manifest.json` 비어 있음) → 기기 TTS 에 의존.
- 언어 배지색 `AppColors.lusa = #D4475A`(talkverse.uk 폴란드어 카드 `--c`).

## 3. 콘텐츠 — 자체 제작만

- 생성기 **`tools/content_pl.py`** 가 `assets/data/**`(회화 `dialogues/L1.json`·`_meta.json`, 표현 포인트 `grammar/lesson1.json`, 단어 `vocab/travel_words.json`·`travel_expressions.json`, 빈도 `freq/lang_es_top.csv`) 를 쓴다. 콘텐츠를 고치려면 이 스크립트를 고치고 다시 실행(`python3 tools/content_pl.py`), 그 뒤 `python3 tools/check_dialogues.py` 오류 0 확인.
- **회화는 공통 원칙** https://talkverse.uk/talkverse/dialogue-rules/ 를 따른다(레벨 = 절벽 R1~R4, 턴 수, 독음, 반전, 수위, 메타, 검수). 폴란드어 특이점(독음 표기표·턴 길이·성별판)은 `docs/DIALOGUE_PL.md`.
- 등장인물 A 민수(한국인 학습자·남) · B 카시아(폴란드 현지인·여, 친구) · C 직원·행인. 표준 폴란드어, 크라쿠프 배경. 낯선 사이·거래 = pan/pani 존칭, 친구 = ty 반말.
- **저작권(사용자 지시 2026-11-02)**: 교재·자막 등 출판물 문장을 앱·저장소에 넣지 않는다. 책 이름·출처도 파일·커밋에 쓰지 않는다. 코퍼스는 빈도·순위 통계만. 참고 자료는 저장소 밖에 둔다.
- `grammar/verbs_core.json` 은 없다(템플릿의 동사 활용 화면은 비어 있음 — 폴란드어 활용표를 넣을 때 추가).

## 4. 계정·결제 — Talkverse ID + 평생 이용권 (2026-11-02, 한자앱 구성 그대로) · Supabase 금지

- 가이드 `~/talkverse/TALKVERSE_ID_APP_GUIDE.md`(서버·공용 클라이언트 = talkverse.uk 세션 담당). 값: client_id `pl` · 딥링크 `talkverse.pl://auth` · 이용권 lang `pl`(서버 플랜 `lang_pl_life`) · 상품 iOS `com.talkverse.pl.lifetime` / Play `lang_pl` · 번들 iOS·Android `com.talkverse.pl`.
- 코드: `lib/data/account.dart`·`purchase.dart`(한자앱에서 복사, 상수만 바꿈 — 고칠 일은 talkverse.uk 세션에 요청), `lib/data/entitlement.dart`(무료 = 회화 앞 `freeEpisodes`=3편 + 단어·표현·빈도·문법·카드 전부, 유료 = 회화 4편부터 — **경계는 임시값, 사용자 확인 필요**), `lib/screens/login_screen.dart`·`paywall_screen.dart`, 프로필의 `_AccountSection`(로그인·로그아웃·계정 삭제·평생 이용권·구매 복원), `main.dart` 의 `Account.load()`·`Purchase.configure`. 계정·결제 문구는 `tk(ko, en)`(한국어 외 표시 언어는 영어).
- 로그인은 **선택**(안 해도 모든 기능), 결제도 로그인 없이 됨 — 유지. Android `CallbackActivity`(scheme `talkverse.pl`), iOS `Runner/Runner.entitlements`(applesignin) + pbxproj SystemCapabilities(SignInWithApple·InAppPurchase).
- **사용자 몫**: 개발자 포털 App ID `com.talkverse.pl` 에 Sign in with Apple capability 켜기(명령줄 자동 서명으로는 안 켜짐), App Store Connect 인앱 구입 비소모성 `com.talkverse.pl.lifetime` · Play 일회성 `lang_pl` 등록, 데모 계정 review@talkverse.uk 에 lang pl 부여(talkverse.uk 세션). 심사 문안 `docs/store/review_notes.md`·`data_safety.md`.
- 학습 동기화(선택, 1.1) = `https://auth.talkverse.uk/v1/pl/…`. Supabase 는 쓰지 않는다(2026-10-26 사용자 결정).

## 5. 아이콘·톤

- 아이콘 = talkverse.uk 세션이 넣는다(`~/talkverse/branding/make_icon.py`, 글자 「Ł」, Helvetica Neue Medium). **직접 만들지 말 것, `flutter_launcher_icons` 금지**(iOS 번들 ID 를 망가뜨림 — pubspec 에서 뺐다). iOS 는 `AppIcon.appiconset` 에 1024 기본·다크·틴티드 3장만.
- 화면 톤 = `~/talkverse/branding/TONE.md`(아랍어앱에서 이미 적용된 상태로 복사됨).

## 6. 배포

- **Zealot 앱이름: 폴란드어유니버스** — `bash tools/zealot_push.sh ["변경 한 줄"]`(최근 release APK 를 올림, 서명 SHA-1 이 §1 과 다르면 거부). 빌드: `flutter build apk --release --build-number=<직전보다 큰 수>`; 첫 Zealot 빌드 번호 = 1(2026-11-02, https://apps.talkverse.uk/PIaqQ/172).
- PC 백업: `D:\OneDrive\app project\polish_universe\polish_universe-latest.apk`(+ `-latest.txt` 판별 파일) — 빌드마다.
- iOS: `bash tools/ios_release.sh` (아카이브 → 자동 서명 export → PC 백업 → App Store Connect 업로드). git 커밋이 있어야 끝까지 돈다. App Store Connect 에 앱 레코드(번들 ID `com.talkverse.pl`)가 없으면 `missingApp` → 사용자가 레코드를 만든 뒤 `--no-build` 로 재실행.
- GitHub 저장소 `talkverselab/talkverse-pl`(공개) — **사용자 결정 대기**(세션이 `gh repo create` 하지 않는다). 생기면 `release.yml` 이 main 푸시마다 서명 APK 를 `latest` 릴리스에 올리고 앱 안 「앱 업데이트」가 받는다(`lib/services/update_service.dart` 의 repo 가 이 이름).
- 공개 저장소 규칙: 출처(자막·말뭉치·책·영상 이름) 금지, 저작권 원문 금지. 커밋은 바꾼 파일만 경로 지정(`git add -A` 금지, 첫 커밋 제외). 커밋 전 `git status --short | grep -iE "jks|key\.properties"` 가 비어 있어야 한다.

## 7. 템플릿 공통 규칙(아랍어앱에서 그대로)

- 표시 언어 4종(한국어/English/日本語/中文): UI 문구는 `tr('한국어')`/`trf()`, 번역은 `lib/core/l10n_dict.dart`(12개 앱 공용 원본 `_update_kit/l10n/l10n_dict.dart`). 콘텐츠는 번역 대상 아님. `const Text(tr(...))` 금지.
- 플랫폼 판단은 `lib/core/platform.dart` 의 `isIOS`/`isAndroid` 만. 화면 아래 고정 버튼은 `bottomInset(context)` 를 더한다. iOS 오디오 카테고리(playback) 코드 지우지 말 것. 「앱 업데이트」 타일은 Android 전용.
- `ios/Runner/Info.plist` 의 마이크·음성 인식 권한 문구를 지우면 iOS 크래시. `ITSAppUsesNonExemptEncryption=false` 있음.
- 폰 케이블 설치는 `adb install --user 0 -r <apk>`(듀얼 메신저 프로필 복제 방지).
