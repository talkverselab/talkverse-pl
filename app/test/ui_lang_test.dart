import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/l10n.dart';

void main() {
  tearDown(() => UiLang.apply('ko', const []));

  test('한국어일 때는 그대로, 한글이 없으면 그대로', () {
    expect(UiLang.tr('저장'), '저장');
    expect(tr('저장'), '저장');
    UiLang.apply('de', const ['{"s":{"저장":"Speichern"},"t":[]}']);
    expect(UiLang.tr('Cześć'), 'Cześć');
  });

  test('묶음에 있으면 그 번역, 없으면 옛 사전(영어), 그래도 없으면 한국어', () {
    UiLang.apply('de', const ['{"s":{"저장":"Speichern","{0}일차":"Tag {0}"},"t":[["{0} 로그인은 준비 중입니다.","{0}-Anmeldung folgt."]]}']);
    expect(tr('저장'), 'Speichern');
    expect(trf('{0}일차', [3]), 'Tag 3');
    expect(UiLang.tr('Google 로그인은 준비 중입니다.'), 'Google-Anmeldung folgt.');
    expect(tr('새 단어'), 'New words'); // 옛 영어 사전
    expect(tr('사전에도 없는 말'), '사전에도 없는 말');
    expect(tk('저장', 'Save'), 'Speichern');
    expect(tk('없는 말', 'Fallback'), 'Fallback');
  });

  test('목록 22개 — 한국어 + 번역 21개, 코드가 겹치지 않음', () {
    expect(UiLang.langs.length, 22);
    expect(UiLang.langs.map((l) => l.$1).toSet().length, 22);
    expect(UiLang.langs.first.$1, 'ko');
  });
}
