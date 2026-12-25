import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/l10n.dart';
import 'package:polish_universe/services/chunk_index_service.dart';
import 'package:polish_universe/data/db/app_database.dart';
import 'package:polish_universe/services/word_lookup.dart';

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

  test('회화 낱말 칩: 한국어 뜻이 같은 다른 낱말의 번역을 가져오지 않는다', () {
    WordRow row(String w, String ko) => WordRow(rank: 1, word: w, meaningKo: ko);
    UiLang.apply('de', const ['{"s":{"배":"Schiff","(나는) 해야 한다":"(ich) muss","걷다 / 가다":"gehen / laufen"},"c":{"brzuch|배":"Bauch"}}']);
    expect(WordLookup.gloss(row('brzuch', '배')), 'Bauch');
    expect(WordLookup.gloss(row('statek', '배')), 'Schiff');
    expect(WordLookup.shortGloss(row('muszę', '(나는) 해야 한다')), isNotEmpty);
    expect(WordLookup.shortGloss(row('iść', '걷다 / 가다')), 'gehen');
    expect(WordLookup.gloss(null), isNull);
  });

  test('이름이 든 문장: 영어를 밑에 깔아도 21개 언어 모두 고른 언어로 나온다', () {
    // 앱과 같은 차례(영어 화면 문구·영어 뜻풀이·고른 언어 화면 문구·고른 언어 뜻풀이)
    Map<String, String> named(String c) => {
          for (final f in Directory('data/i18n/content_tr/$c').listSync().whereType<File>().where((f) => f.path.endsWith('.json')))
            for (final e in (json.decode(f.readAsStringSync()) as Map<String, dynamic>).entries)
              if (e.key.contains('{name}') && '${e.value}'.isNotEmpty) e.key: '${e.value}',
        };
    String content(Map<String, String> m) =>
        json.encode({'s': <String, String>{}, 't': [for (final e in m.entries) [e.key.replaceAll('{name}', '{0}'), e.value.replaceAll('{name}', '{0}')]]});
    String ui(String c) => File('assets/data/i18n/$c.json').readAsStringSync();
    final en = named('en');
    expect(en.length, greaterThan(60));
    for (final c in UiLang.langs.map((l) => l.$1).where((c) => c != 'ko')) {
      final own = named(c);
      expect(own.keys.toSet(), en.keys.toSet(), reason: c);
      UiLang.apply(c, [ui('en'), content(en), if (c != 'en') ...[ui(c), content(own)]]);
      for (final e in own.entries) {
        expect(UiLang.tr(e.key.replaceAll('{name}', 'Minsu')), e.value.replaceAll('{name}', 'Minsu'), reason: c);
      }
    }
    UiLang.apply('de', [ui('en'), content(en)]); // 고른 언어 묶음이 아직 없으면 영어
    expect(UiLang.tr(en.keys.first.replaceAll('{name}', 'Minsu')), en.values.first.replaceAll('{name}', 'Minsu'));
  });

  test('앞에 그림 글자를 붙인 메모: 숫자로 시작해도 옮긴다', () {
    UiLang.apply('de', const ['{"s":{"5부터는 lat":"ab 5: lat","그래":"ja"},"t":[]}']);
    expect(UiLang.tr('💡 5부터는 lat'), '💡 ab 5: lat');
    expect(UiLang.tr('✎ 그래'), '✎ ja');
  });

  test('뜻으로 찾기: 고른 화면 언어의 뜻에서도 찾는다', () {
    const all = [IndexedSentence('Masz chwilę?', '', '시간 있어?', '', 'female'), IndexedSentence('Dobranoc!', '', '잘 자!', '', 'female')];
    UiLang.apply('de', const ['{"s":{"시간 있어?":"Hast du Zeit?","잘 자!":"Gute Nacht!"},"t":[]}']);
    expect(ChunkIndexService.byMeaning(all, 'nacht').map((s) => s.tl), ['Dobranoc!']);
    expect(ChunkIndexService.byMeaning(all, 'a'), isEmpty);
    UiLang.apply('th', const ['{"s":{"잘 자!":"ราตรีสวัสดิ์"},"t":[]}']);
    expect(ChunkIndexService.byMeaning(all, 'ราตรี').map((s) => s.tl), ['Dobranoc!']);
  });
}
