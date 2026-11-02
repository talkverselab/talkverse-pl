# 데이터 안전 / 앱 개인정보 보호 답안 (2026-11-02 — 로그인·인앱 구입 포함)

한자앱 `docs/store/data_safety.md` 를 옮김. 근거(1.0 앱 사실): **Talkverse 계정 로그인은 선택**(구글·네이버·카카오·Apple, 이메일(데모); 서버 auth.talkverse.uk = Cloudflare). 로그인하면 이메일·이름(제공자가 주는 범위)·계정 ID·세션 토큰을 서버에 저장. **인앱 구입** 1개(비소모성 평생 이용권 `com.talkverse.pl.lifetime` / Play `lang_pl`) — 결제는 App Store/Google Play, 앱·서버는 영수증만 확인. 학습 기록·설정은 기기 안(Drift SQLite·shared_preferences)에만. 마이크·음성 인식 = 말하기 연습에서 기기 음성 인식만(저장·전송 없음). Android 「앱 업데이트」는 GitHub 공개 릴리스에서 APK 를 받는다(Android 사이드로드판만, Play 판에선 빼야 함). 광고·분석·크래시 SDK 없음. 추적 없음.

## App Store — 앱 개인정보 보호(App Privacy)

| 질문 | 답 |
|---|---|
| 이 앱에서 데이터를 수집하나요? | **예** |
| 연락처 정보 → 이메일 주소 | 수집 · **앱 기능**(계정 로그인·구매 복원) · 사용자와 연결됨 · 추적 아님 |
| 연락처 정보 → 이름 | 수집(로그인 제공자가 넘기는 경우만, 선택) · 앱 기능 · 사용자와 연결됨 · 추적 아님 |
| 식별자 → 사용자 ID | 수집(Talkverse 계정 ID) · 앱 기능 · 사용자와 연결됨 · 추적 아님 |
| 구매 → 구매 내역 | 수집(이용권 복원·기기 간 공유) · 앱 기능 · 사용자와 연결됨 · 추적 아님 |
| 오디오 데이터 | **수집 안 함**(음성 인식은 기기에서, 서버로 보내지 않음) |
| 사용 데이터·진단·위치·건강·금융·검색·기타 | **수집 안 함** |
| 추적(ATT) | **아니요** |
| 개인정보처리방침 URL | 폴란드어앱 방침 페이지(talkverse.uk 세션에 요청 — 2026-11-02 `https://talkverse.uk/pl/privacy/` 없음) |

- 1.1 에서 진도 동기화(`/v1/pl/…`)를 넣으면 **사용자 콘텐츠 → 기타(학습 진도)** 추가.
- Privacy Manifest: `NSPrivacyTracking=false`, 수집 유형 EmailAddress·Name·UserID·PurchaseHistory(linked, AppFunctionality). 한자앱도 아직 `PrivacyInfo.xcprivacy` 파일이 없음 — 넣을 때 같이.

## Google Play — 데이터 보안(Data safety)

| 질문 | 답 |
|---|---|
| 사용자 데이터 수집·공유 | **예(수집)**, 공유 없음 |
| 수집 항목 | 개인 정보 → 이메일 주소·이름(선택, 계정 관리)·사용자 ID(계정 관리) / 금융 정보 → 구매 내역(앱 기능) |
| 필수 여부 | 모두 **선택**(로그인·구매 때만) |
| 전송 중 암호화 | **예**(HTTPS) |
| 삭제 요청 | **예** — 앱 안 "프로필 → 계정 → 계정 삭제" + https://talkverse.uk/account/delete |
| 광고 / 광고 ID | 아니요 / 아니요 |
| 앱 액세스 권한 | 모든 기능 로그인 없이 사용 가능 — 안내에 데모 계정(review@talkverse.uk) 적기 |
| 디지털 구매 | **예** — 인앱 구입 |
