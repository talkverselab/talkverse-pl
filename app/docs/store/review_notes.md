# 심사 메모(App Review Notes) · 개인정보처리방침 추가 문안 — 2026-11-02

> 한자앱 `docs/store/review_notes.md` 를 옮겨 앱 이름·잠금 범위만 바꿈(가이드 `~/talkverse/TALKVERSE_ID_APP_GUIDE.md` §5).
> 1.0 심사판 = 회화 앞 3편·단어·표현·빈도·문법 무료 + 회화 4편 이후 평생 이용권 + Talkverse ID 로그인(선택) + 인앱 구입.

## App Store Connect "심사 정보 → 메모"

```
[로그인] 로그인은 선택입니다. 모든 학습 기능은 로그인 없이 사용할 수 있고, 로그인은 구매 복원과 기기 간 이용권 공유에만 쓰입니다.
- 로그인 화면: 아래 탭 "프로필" → 계정 → 로그인. Apple로 로그인 + 이메일 로그인(심사·테스트용).
- 데모 계정(이메일 로그인): review@talkverse.uk / 비밀번호: <Doppler keys/prd TALKVERSE_REVIEW_ACCOUNT 에서 복사해 여기 입력> — 이 계정에는 폴란드어 평생 이용권(lang pl)이 들어 있어 잠긴 회화가 열립니다.
- 계정 삭제: 프로필 → 계정 → 계정 삭제(확인 창) → 서버에서 개인정보가 삭제되고 모든 기기에서 로그아웃됩니다.
[인앱 구입] 비소모성 "평생 이용권"(com.talkverse.pl.lifetime) 1개. 홈 → 회화 → 4편 이후(자물쇠 표시)를 누르면 안내 창이 뜨고 [평생 이용권 구매 ₩…] 로 구매, [이전 구매 복원] 으로 복원합니다. 프로필 → 계정 → 평생 이용권 에서도 열 수 있습니다. Sandbox 계정으로 시험할 수 있고, 로그인 없이도 구매·복원이 됩니다.
[마이크] 말하기 연습에서만 마이크·음성 인식을 씁니다(기기 음성 인식, 녹음 파일을 저장·전송하지 않음).

[Sign-in] Optional. Every learning feature works without an account; sign-in is only for restoring purchases across devices.
- Where: bottom tab "Profile" → Account → Sign in (Sign in with Apple, or email sign-in for review/testing).
- Demo account (email sign-in): review@talkverse.uk / password: <paste from Doppler> — it already owns the Polish Lifetime Pass, so locked conversations open.
- Account deletion: Profile → Account → Delete account (confirmation) → personal data is deleted server-side and all sessions are revoked.
[IAP] One non-consumable "Lifetime Pass" (com.talkverse.pl.lifetime). Home → Conversation → any episode from #4 (lock icon) → sheet → [Buy Lifetime Pass ₩…], [Restore purchases]. Also Profile → Account → Lifetime Pass. Works with a Sandbox account; sign-in is not required to buy or restore.
[Microphone] Used only in speaking practice (on-device speech recognition; no recordings are stored or sent).
```

## App Store "앱 개인정보 보호" 답 — `data_safety.md` 참고

## 개인정보처리방침 추가 문안(폴란드어앱 방침 페이지 — talkverse.uk 세션에 반영 요청; 2026-11-02 현재 https://talkverse.uk/pl/privacy/ 는 404)
```
계정(선택)
폴란드어유니버스는 로그인 없이 쓸 수 있습니다. Talkverse 계정으로 로그인하면 다음을 처리합니다.
- 수집 항목: 이메일 주소, 이름(Apple·Google 등 로그인 제공자가 전달하는 범위), 계정 ID, 로그인 시각·기기 식별 토큰.
- 목적: 로그인 유지, 구매(평생 이용권) 복원과 기기 간 공유, 고객 문의 응대.
- 보관: 계정 삭제 시 즉시 삭제(구매·주문 기록은 관계 법령에 따라 회계 목적으로 사용자 ID 만 남깁니다).
- 삭제 방법: 앱 → 프로필 → 계정 → 계정 삭제, 또는 https://talkverse.uk/account/delete 안내, 또는 talkverse.lab@gmail.com 으로 요청.
- 처리 위탁·국외 이전: 계정 서버는 Cloudflare(미국 등 글로벌 리전)에서 운영됩니다.

결제
평생 이용권 결제는 Apple App Store 또는 Google Play 가 처리하며, 앱은 카드 정보를 받지 않습니다. 앱은 구매 영수증(거래 번호·상품 ID)만 확인해 이용권을 적용합니다.
```

## IAP 상품 심사 스크린샷
- 잠금 안내 시트(회화 4편 누르기) 캡처 → 상품 등록 화면 "심사 정보 → 스크린샷"에 업로드. 아직 캡처 없음.
