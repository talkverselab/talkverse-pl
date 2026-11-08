import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/screens/alphabet_screen.dart';
import 'package:polish_universe/services/pl_phonetics.dart';
import 'package:polish_universe/widgets/letter_sound_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 문자와 발음(2026-11-08) — 묶음 칩·격자·시트가 폰·아이패드 너비에서 넘침 없이 그려지는지.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('자료: 44글자, 묶음별 9·23·12, 모음은 모음 차트가 있다', () {
    expect(plSounds.length, 44);
    expect([0, 1, 2].map((g) => plSounds.where((s) => s.group == g).length).toList(), [9, 23, 12]);
    for (final s in plSounds.where((s) => s.vowel)) {
      expect(plVowelChartOf(s.letter), isNotNull, reason: s.letter);
    }
  });

  for (final size in const [Size(360, 740), Size(684, 768), Size(1024, 768)]) {
    testWidgets('격자 ${size.width}', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: AlphabetScreen()));
      await t.pump();
      expect(find.text('A a'), findsOneWidget);
      await t.tap(find.text('이중 문자·연음 12'));
      await t.pump();
      expect(find.text('Sz'), findsOneWidget);
      await t.tap(find.text('자음 23'));
      await t.pump();
      expect(find.text('Ł ł'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('시트 ${size.width}', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final s in [plSounds.first, plSounds.firstWhere((x) => x.letter == 'ł'), plSounds.firstWhere((x) => x.letter == 'dzi')]) {
        await t.pumpWidget(MaterialApp(home: Scaffold(body: LetterSoundSheet(sound: s, color: Colors.red))));
        await t.pump();
        expect(find.text('IPA [${s.ipa}]'), findsOneWidget);
        expect(t.takeException(), isNull);
      }
      await t.pump(const Duration(seconds: 2)); // 자동 재생 타이머
    });
  }
}
