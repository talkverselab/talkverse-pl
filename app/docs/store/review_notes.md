# 심사 메모(App Review Notes) · 개인정보처리방침 추가 문안 — 2026-11-02

> 한자앱 `docs/store/review_notes.md` 를 옮겨 앱 이름·잠금 범위만 바꿈(가이드 `~/talkverse/TALKVERSE_ID_APP_GUIDE.md` §5).
> 4.3 대비 문단·스크린샷 순서는 `docs/STORE_PRODUCTS.md` §2. **아직 유료로 잠근 기능이 없다**(`Entitlement.lockEnabled=false`) — 이용권은 프로필 → 계정에서 살 수 있지만 지금은 모든 기능이 무료(무엇을 잠글지는 사용자 결정 대기). 잠금이 생기면 아래 [인앱 구입] 문안을 고칠 것.

## App Store Connect "심사 정보 → 메모"

```
[로그인] 로그인은 선택입니다. 모든 학습 기능은 로그인 없이 사용할 수 있고, 로그인은 구매 복원과 기기 간 이용권 공유에만 쓰입니다.
- 로그인 화면: 아래 탭 "프로필" → 계정 → 로그인. Apple로 로그인 + 이메일 로그인(심사·테스트용).
- 데모 계정(이메일 로그인): review@talkverse.uk / 비밀번호: <Doppler keys/prd TALKVERSE_REVIEW_ACCOUNT 에서 복사해 여기 입력> — 이 계정에는 폴란드어 평생 이용권(lang pl)이 들어 있어 잠긴 회화가 열립니다.
- 계정 삭제: 프로필 → 계정 → 계정 삭제(확인 창) → 서버에서 개인정보가 삭제되고 모든 기기에서 로그아웃됩니다.
[인앱 구입] 자동 갱신 구독 lang_pl_1m·lang_pl_3m·lang_pl_1y·all_1y, 비소모성 lang_pl_life·all_life(평생 = 서비스 운영 기간 동안). 프로필·설정 → 계정 → 이용권 → 상품 선택, [구매 복원]. 결제 시트에 자동 갱신·해지 방법, 이용약관·개인정보처리방침 링크가 있습니다. Sandbox 계정으로 시험할 수 있고, 로그인 없이도 구매·복원이 됩니다.
[마이크] 말하기 연습에서만 마이크·음성 인식을 씁니다(기기 음성 인식, 녹음 파일을 저장·전송하지 않음).

[Sign-in] Optional. Every learning feature works without an account; sign-in is only for restoring purchases across devices.
- Where: bottom tab "Profile" → Account → Sign in (Sign in with Apple, or email sign-in for review/testing).
- Demo account (email sign-in): review@talkverse.uk / password: <paste from Doppler> — it already owns the Polish Lifetime Pass, so locked conversations open.
- Account deletion: Profile → Account → Delete account (confirmation) → personal data is deleted server-side and all sessions are revoked.
[IAP] Auto-renewable subscriptions lang_pl_1m / lang_pl_3m / lang_pl_1y / all_1y and non-consumables lang_pl_life / all_life ("lifetime" = for as long as the service operates). Profile & Settings → Account → Pass → choose a plan, [Restore purchases]. The sheet shows auto-renewal and cancellation terms with Terms of Use and Privacy Policy links. Works with a Sandbox account; sign-in is not required to buy or restore.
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
