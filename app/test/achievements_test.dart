import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/theme.dart';
import 'package:polish_universe/screens/achievement_screen.dart';
import 'package:polish_universe/services/achievement_service.dart';
import 'package:polish_universe/services/achievements.dart';
import 'package:polish_universe/services/dialogue_service.dart';
import 'package:polish_universe/services/pl_phonetics.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 달성률·배지(VI_STANDARD 2-8): 전체 % · 갈래별 막대 · 배지 20개 · 연속 일수.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // 이 기능이 없던 앱에서 쌓인 기록 — 12-01·12-02 에 편을 끝냄.
  setUp(() => SharedPreferences.setMockInitialValues({
        'pl_migrated_v1': true,
        'pl_achievements_v1': json.encode({
          'episodes': <String, String>{},
          'cards': <String, List<int>>{},
          'daily': {
            '2026-12-01': {'episodes': 1},
            '2026-12-02': {'episodes': 1},
          },
        }),
      }));

  test('연속 일수: 오늘(없으면 어제)부터 거꾸로 이어진 날', () {
    final now = DateTime(2026, 12, 3, 10);
    expect(Achieve.streakOf({'2026-12-03', '2026-12-02', '2026-12-01', '2026-11-29'}, now), 3);
    expect(Achieve.streakOf({'2026-12-02', '2026-12-01'}, now), 2); // 오늘 아직 안 함
    expect(Achieve.streakOf({'2026-11-30'}, now), 0);
  });

  test('배지 20개 · 갈래(글자·언어감각·L0·회화 단계) · 옛 기록의 날도 셈 · 기록이 쌓이면 오름', () async {
    var s = await Achieve.snapshot(now: DateTime(2026, 12, 3));
    expect(s.badges.map((b) => b.id).toSet().length, 20);
    expect(s.area('alpha')!.total, plSounds.length);
    expect(plSounds.map((x) => x.letter).toSet().length, plSounds.length); // 글자가 겹치면 100% 가 안 된다
    expect(plSounds.where((x) => x.vowel).length, 9);
    expect(s.area('l0')!.total, greaterThan(0));
    expect(s.area('sense')!.total, greaterThan(0));
    for (final lv in DialogueService.levels) {
      expect(s.area('dlg_$lv'), isNotNull, reason: lv);
    }
    expect(s.area('dlg_R1')!.label, '초보 회화');
    expect(s.overall, 0);
    expect(s.streak, 2);
    expect(s.studyDays, 2);
    expect(s.earned, 0);

    for (final l in plSounds.where((l) => l.vowel)) {
      await Achieve.mark('alpha', l.letter);
    }
    await AchievementService.instance.markEpisodeDone(DialogueService.instance.list(region: 'R1').first.id);
    await Achieve.touch(now: DateTime(2026, 12, 3));
    s = await Achieve.snapshot(now: DateTime(2026, 12, 3));
    expect(s.area('alpha')!.done, 9);
    expect(s.streak, 3);
    for (final id in ['alpha1', 'dlg1', 'streak3']) {
      expect(s.badges.firstWhere((b) => b.id == id).earned, isTrue, reason: id);
    }
    expect(s.area('dlg_R1')!.done, 1);
    expect(s.overall, greaterThan(0));
  });

  test('새 문구는 21개 언어 묶음에 다 있음', () async {
    final s = await Achieve.snapshot();
    final need = {for (final b in s.badges) ...[b.title, b.how], for (final a in s.areas) ...[a.title, a.unit, ?a.level], '전체 달성률', '{0} 회화', '{0}일'};
    const codes = ['en', 'ja', 'zh-Hant', 'th', 'vi', 'id', 'ms', 'fil', 'my', 'km', 'lo', 'hi', 'uz', 'kk', 'mn', 'es', 'pt', 'de', 'fr', 'it', 'nl'];
    for (final c in codes) {
      final j = json.decode(await File('assets/data/i18n/$c.json').readAsString()) as Map<String, dynamic>;
      final have = {...(j['s'] as Map).keys, for (final t in j['t'] as List) (t as List)[0]};
      expect(need.difference(have), isEmpty, reason: c);
    }
  });

  testWidgets('달성률 탭·홈 요약 띠가 그려짐', (t) async {
    await t.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const Scaffold(body: Column(children: [AchSummaryCard(), Expanded(child: AchievementPane())]))));
    for (var i = 0; i < 40 && find.byKey(const ValueKey('ach-overall')).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    expect(find.byKey(const ValueKey('ach-summary')), findsOneWidget);
    expect(find.byKey(const ValueKey('ach-overall')), findsOneWidget);
    expect(find.byKey(const ValueKey('ach-area-alpha')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
