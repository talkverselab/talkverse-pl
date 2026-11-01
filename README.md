# 폴란드어유니버스 (Talkverse PL)

한국어 화자 대상 폴란드어 학습 앱 — Flutter (Material 3) + Drift, 번들 JSON 콘텐츠(자체 제작).
2026-11-02 아랍어앱(es형 템플릿)을 복사해 만든 단일 앱(`com.talkverse.pl`).

## 구조
- `app/` Flutter 앱 — 규칙은 `app/CLAUDE.md`
- `app/tools/content_pl.py` 콘텐츠 생성기(회화·표현 포인트·단어·빈도 → `app/assets/data/`)
- `app/tools/check_dialogues.py` 회화 자동 검사 · `app/tools/make_review_prompts.py` 교차 검수 프롬프트(`app/docs/review/`)
- `app/docs/DIALOGUE_PL.md` 회화 규칙(공통 원칙 링크 + 폴란드어 특이점·독음 표기표)
- `docs/` 이관·설계 메모

## 실행
```bash
cd app
flutter pub get
flutter run -d <device>
```
