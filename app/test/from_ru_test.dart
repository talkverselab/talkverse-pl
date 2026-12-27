import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/theme.dart';
import 'package:polish_universe/data/db/app_database.dart';
import 'package:polish_universe/embed.dart';
import 'package:polish_universe/screens/achievement_screen.dart';
import 'package:polish_universe/screens/main_screen.dart';
import 'package:polish_universe/services/dialogue_service.dart';
import 'package:polish_universe/services/ko_particle.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 러시아어앱에서 옮긴 것(2026-12-27): 조사 맞춤 · 남자 상대역 목소리 · 홈의 달성률 띠와 메뉴 동그라미.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => appDb = AppDatabase(NativeDatabase.memory()));

  test('장면 설명의 조사는 이름 받침에 맞춘다', () {
    expect(fillKoName('A가 늦는다', '나'), '내가 늦는다');
    expect(fillKoName('A 가 늦는다', '지현'), '지현이 늦는다');
    expect(fillKoName('{name}을 기다린다', '민수'), '민수를 기다린다');
  });

  test('채팅 편의 남자 이름은 남자 목소리', () {
    Dialogue d(String name) => Dialogue.fromJson({'id': 'x', 'level': 'R1', 'speakers': {'A': '{name}', 'B': name}, 'turns': const []});
    for (final n in ['Tomek', 'Dawid', 'Filip', 'Kamil', 'Paweł', 'Kuba']) {
      expect(d(n).voiceGender('B'), 'male', reason: n);
    }
    expect(d('Kasia').voiceGender('B'), 'female');
  });

  // 자산 캐시가 앞 시험의 가짜 시간에 묶여 한 시험 안에서 폭만 바꾼다
  testWidgets('홈: 달성률 띠·메뉴 동그라미가 폰·태블릿 폭에서 넘치지 않고 그려짐', (t) async {
    SharedPreferences.setMockInitialValues({'pl_migrated_v1': true});
    t.view.physicalSize = const Size(360, 2600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const HomeScreen()));
    for (var i = 0; i < 60 && find.byKey(const ValueKey('ach-summary')).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    for (final w in const [360.0, 300.0, 684.0]) {
      t.view.physicalSize = Size(w, 2600);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const ValueKey('ach-summary')), findsOneWidget, reason: '$w');
      expect(find.byType(AchRing), findsNWidgets(3), reason: '$w');
      expect(t.takeException(), isNull, reason: '$w');
    }
  });
}
