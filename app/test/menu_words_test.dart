import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/screens/about_screen.dart';
import 'package:polish_universe/screens/word_freq_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 2026-11-07 단어·메뉴 개편 — 폰·아이패드 칸 너비에서 넘침 없이 그려지는지.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // 자산 캐시가 앞 테스트의 가짜 시간에 묶여 한 실행에 절벽 단어는 한 너비만 돈다: --dart-define=W=684
  const w = int.fromEnvironment('W', defaultValue: 360);
  testWidgets('절벽 단어 $w', (t) async {
      const size = Size(w * 1.0, 768);
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: WordFreqScreen()));
      for (var i = 0; i < 40 && find.text('1단원').evaluate().isEmpty; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('1단원'), findsOneWidget);
      expect(find.textContaining('회화 단어 포함'), findsOneWidget);
      await t.tap(find.textContaining('회화 단어 포함'));
      await t.pump();
      await t.dragUntilVisible(find.text('회화'), find.byType(ListView).first, const Offset(-120, 0)); // 좁은 폭은 구간 칩이 옆으로 밀린다
      await t.pump();
      await t.tap(find.text('회화'), warnIfMissed: false);
      await t.pump();
      expect(find.text('회화 1-20'), findsOneWidget);
      expect(t.takeException(), isNull);
  });

  for (final size in const [Size(360, 740), Size(684, 768), Size(1024, 768)]) {
    testWidgets('앱 소개 ${size.width}', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: AboutScreen()));
      await t.pump();
      expect(find.text('1-136'), findsOneWidget);
      expect(find.text('1940-2000'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
