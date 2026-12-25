import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/services/art_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('낱말 그림은 낱말이 정확히 맞을 때만 — 순위 번호가 같은 다른 낱말의 그림을 가져오지 않는다', () async {
    // 앱 낱말표에서 「w」의 순위와 같은 번호를 다른 낱말에 준 그림 목록
    final w = File('assets/data/freq/cliff_words_pl.csv').readAsLinesSync().map((l) => l.split(',')).firstWhere((c) => c.length > 1 && c[1] == 'w');
    SharedPreferences.setMockInitialValues({
      'pl_art_manifest_pl_at': DateTime.now().millisecondsSinceEpoch,
      'pl_art_manifest_pl_v1': json.encode({
        'base': 'https://example.test/art/',
        'items': [
          {'word': 'gołąbki', 'rank': int.parse(w[0]), 'key_512': 'pl/512/golabki.webp'},
        ],
      }),
    });
    final art = ArtService.instance;
    expect(await art.urlFor('gołąbki'), 'https://example.test/art/pl/512/golabki.webp');
    expect(await art.urlFor('w'), isNull);
    expect(art.urlForSync('w'), isNull);
    expect(await art.urlInText('w domu'), isNull);
  });

  test('낱말표에 대문자로 시작하는 낱말(고유명사)은 확인한 일곱 개뿐이다', () {
    const ok = {'Jezus', 'Chrystus', 'Europa', 'Mikołaj', 'Niemcy', 'Afryka', 'Londyn'}; // Mikołaj = 산타클로스
    final words = File('assets/data/freq/cliff_words_pl.csv').readAsLinesSync().skip(1).map((l) => l.split(',')).where((c) => c.length > 1).map((c) => c[1]);
    expect({for (final x in words) if (x.isNotEmpty && x[0] != x[0].toLowerCase()) x}, ok);
  });

  test('낱말표: 자막 조각·영어 낱말이 없고, 같은 낱말이 두 번 나오지 않는다', () {
    final words = File('assets/data/freq/cliff_words_pl.csv').readAsLinesSync().skip(1).map((l) => l.split(',')).where((c) => c.length > 1).map((c) => c[1]).toList();
    expect(words.toSet().length, words.length);
    expect(words.toSet().intersection({'the', 'it', 'of', 'in', 'you', 'and', 'sir', 's', 'd', 't', 'owi', 'cie', 'musze', 'prosze'}), isEmpty);
    expect(words, containsAll(['cię', 'muszę', 'proszę', 'z dala', 'wynoś się', 'dowiedzieć się']));
  });
}
