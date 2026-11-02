# HANDOFF — talkverse-pl (폴란드어유니버스)

## 2026-11-02 — 앱 생성(아랍어앱 복사) · 첫 빌드 · Zealot · iOS

사용자 지시: `~/talkverse/_hub/HANDOFF_new_lang_app_from_ar.md` 대로 아랍어앱(`~/talkverse/ar`)을 복사해 폴란드어 앱(pl, `com.talkverse.pl`, 폴란드어유니버스)을 만들고 빌드·Zealot·iOS 까지, 끝나면 M6 에 한 줄.

### 한 것
- `~/talkverse/ar` 커밋 상태(`63f95cf`)를 `git archive` 로 복사(`arzen/`·`app/supabase/`·옛 브랜딩 png·아랍어 README/HANDOFF/CLAUDE_UPDATES 제외). 아랍어 흔적(문구·로캘·메뉴 부제·l10n 사전 항목)은 전부 폴란드어로(`grep -P '[\x{0600}-\x{06FF}]' lib` = 0).
- 이름·ID: `polish_universe` / 「폴란드어유니버스」 / `com.talkverse.pl`(Android·iOS 동일), TTS `pl-PL`, 배지색 `#D4475A`(talkverse.uk pl 카드). 템플릿 잔재 고침: 업데이트 저장소 `talkverse-de`→`talkverse-pl`, TTS 음성 필터 `'de'`→`'pl'`, 프로필 `de-DE`·독일 테마 문구, 발음 메뉴 `rr·ñ`→`sz·cz·ł`. `flutter_launcher_icons` 의존성·설정 제거, `analysis_options.yaml` 플랫폼 폴더 제외, `.gitignore` 에 `*.jks`.
- 콘텐츠 자체 제작(콘텐츠 생성 금지 지시가 전달되기 **전에** 만든 것): `app/tools/content_pl.py` → 회화 R1 7편 56턴(공통 원칙 — 턴 6~8, 독음, 반전 1회 `twist`, `flags`, 편 메타 purpose/domain/region/scene/variant/register, `status: draft`) · 표현 포인트 8 · 주제 단어 122 · 빈도 130. `tools/check_dialogues.py` 오류 0(경고 = 단어 목록 밖 어형, 임시 기준). 교차 검수 프롬프트 `app/docs/review/2026-11-02_prompt.md`(Grok·Gemini 결과 파일은 빈 틀). 폴란드어 규칙·독음 표기표 `app/docs/DIALOGUE_PL.md`.
- 서명 키 새로 만듦(alias `polish`, SHA-1 `1d3cdb8c…d10e`) → Doppler `keys/prd` `SIGNKEY_TALKVERSE_PL_ANDROID_APP_SIGNING_KEY_JKS`·`…_KEY_PROPERTIES` + `SIGNKEY_INDEX` 두 줄 추가, PC `D:\keys\talkverse-pl\`. `release.yml` 은 `KEYSTORE_BASE64`·`KEYSTORE_PASSWORD`·`KEY_PASSWORD`·`KEY_ALIAS` 시크릿으로 복원(미얀마어앱과 같음). `zealot_push.sh` `EXPECTED_SHA1` 갱신.
- 아이콘 「Ł」 = talkverse.uk 세션이 넣음(mipmap 5밀도·적응형·iOS 1024 기본/다크/틴티드, 옛 drawable png 삭제).
- `dart analyze` 0건, `flutter test` 통과. `flutter build apk --release --build-number=1` → **Zealot 폴란드어유니버스 0.1.0 (빌드 1) https://apps.talkverse.uk/PIaqQ/172** · PC `D:\OneDrive\app project\polish_universe\polish_universe-latest.apk`(+`-latest.txt`).
- git init(`main`) · 첫 커밋 `84a4ad6`(키 파일 제외 확인). Talkverse ID client_id `pl`·딥링크 `talkverse.pl://auth` 는 talkverse.uk 세션이 등록(앱 `CLAUDE.md` §4).
- iOS: `bash tools/ios_release.sh` — 결과는 아래 「iOS」.

### iOS
- 아카이브(빌드 번호 `2611020143`) → 자동 서명 export **성공**(번들 ID `com.talkverse.pl` 포털 등록) → PC 백업 `D:\OneDrive\app project\polish_universe\ios\polish_universe_0.1.0_2611020143_20261102_0144_84a4ad6_appstore.ipa` → App Store Connect 업로드 **실패 `Error Downloading App Information`(missingApp)** — 앱 레코드가 아직 없음. 사용자가 레코드를 만든 뒤 `bash tools/ios_release.sh --no-build`(새 빌드 번호로 다시 돌려도 됨).

### 남은 일
1. **GitHub 저장소 `talkverselab/talkverse-pl`(공개) 생성 — 사용자 결정 대기.** 만들면 `git remote add origin … && git push -u origin main`, 리포 시크릿 4개 등록(값은 Doppler), 앱 안 「앱 업데이트」가 동작하기 시작.
2. App Store Connect 앱 레코드(번들 ID `com.talkverse.pl`, 이름 폴란드어유니버스, 한국어, SKU) — 없으면 업로드 `missingApp`. 레코드 뒤 `bash tools/ios_release.sh --no-build`.
3. **콘텐츠 생성 금지(사용자 지시 2026-11-02, talkverse.uk 세션 전달, 일본어앱만 예외)** — 해제 전까지 회화·단어·예문·문법 설명·음성·그림을 새로 만들지 않는다. 해제되면: Grok·Gemini 교차 검수 결과 반영, L2(R2)·단어 확장, 성별판(여성 학습자) 치환, 절벽 R 열 연결(`DIALOGUE_PL.md`).
4. **Talkverse ID 로그인 + 평생 이용권 — 붙임(2026-11-02, 보류 해제 뒤 착수)**: `app/CLAUDE.md` §4. 남은 것 = 사용자: App ID Sign in with Apple capability, ASC 인앱 구입 `com.talkverse.pl.lifetime`·Play `lang_pl` 등록, **무료·유료 경계 확인**(임시 = 회화 3편 무료) / talkverse.uk 세션: client_id·딥링크·번들 등록(값 보냄), 데모 계정 lang pl 부여, 폴란드어앱 개인정보처리방침 페이지(`/pl/privacy/` 404) / 서버 영수증 검증은 `/providers` `purchases` 가 false 인 동안 기기 안에서만 잠금 해제.
5. 폰에서 폴란드어 TTS 음성 유무 확인(없으면 소리 없음).

### 2026-11-02 늦게 — 로그인·결제 붙인 뒤 빌드 중단(사용자 지시 대기)
- 코드·설정 커밋 `78182fe`(+ 생성 파일 커밋). `dart analyze` 0 · `flutter test` 통과.
- **Android 빌드 2 실패**: `flutter_secure_storage ^11.2` 가 win32 6 을 요구해 `package_info_plus` 를 ^8 → ^10.2.2 로 올렸더니 `GeneratedPluginRegistrant.java` 가 옛 클래스(`dev.fluttercommunity.plus.packageinfo.PackageInfoPlugin`)를 가리킴 → 재개 시 `flutter clean && flutter pub get` 후 다시 빌드, 그래도 같으면 package_info_plus 10 의 Android 클래스명 확인(`lib/services/update_service.dart` API 도 확인).
- M6 메모리 부족(talkverse.uk 세션 긴급 연락)으로 빌드·iOS 를 멈추고 대기 중. Zealot 빌드 2·iOS 업로드는 아직 안 함.

### 회화 파이프라인 메모(④ — 회화 작성 지시가 있을 때)
- 2026-11-02 사용자 지시(일본어앱 세션 전달): 폴란드어 회화는 **Grok 재작성 뒤 Gemini 검수도** 받는다 — 틀 `~/talkverse/ja/tools/prompts/review_gemini.md`, 결과 `data/review/<편id>_gemini.md`. 몇 편 해 보고 품질이 별로면 중단해도 되며, 그때 사용자에게 "몇 편 해 봤고 이래서 중단" 한 줄 보고. 나머지는 `~/talkverse/LANG_APP_REPLICATE_PROMPT.md` §12 그대로.

