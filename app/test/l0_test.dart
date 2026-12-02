import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/screens/l0_course_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final raw = File('assets/data/sentences/pl_l0_sentences.json').readAsStringSync();

  test('L0 문장: 207개, 하루 20문장, 여성 화자판은 있을 때만 바뀜', () {
    final m = L0Data.parse(raw), f = L0Data.parse(raw, female: true);
    expect(m.length, 207);
    expect({for (final s in m) s.id}.length, m.length);
    expect(m.every((s) => s.pl.isNotEmpty && s.rd.isNotEmpty && s.ko.isNotEmpty), isTrue);
    expect(L0Data.days(m.length), 11);
    expect(L0Data.ofDay(m, 1).length, 20);
    expect(L0Data.ofDay(m, 11).length, 7);
    expect(L0Data.before(m, 3).length, 40);
    final i = m.indexWhere((s) => s.pl == 'Już to zrobiłem.');
    expect(f[i].pl, 'Już to zrobiłam.');
    expect(f[i].rd, isNot(m[i].rd));
    expect(f.first.pl, m.first.pl);
  });

  test('복습 기록: 체크한 문장만 남고, 칭찬 줄만 나온다', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await L0Progress.record({'s001', 's002', 's003', 's004'}, {'s001'});
    expect(a.first, contains('첫 복습'));
    expect(a.any((l) => l.contains('20%')), isTrue);
    expect(await L0Progress.known(), {'s001'});
    await L0Progress.record({'s001', 's002'}, {'s002'});
    expect(await L0Progress.known(), {'s002'});
    expect(L0Progress.cheer(100, 20, 3).any((l) => l.contains('100%')), isTrue);
    expect(L0Progress.cheer(10, 50, 3).join(), isNot(contains('달성!')));
  });

  testWidgets('복습 화면: 답 보기 → 체크 → 끝내면 달성률', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final items = L0Data.parse(raw).take(2).toList();
    await t.pumpWidget(MaterialApp(home: L0ReviewScreen(items: items)));
    expect(find.byKey(const ValueKey('l0-check')), findsNothing);
    await t.tap(find.byKey(const ValueKey('l0-open')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-check')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-stop')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump();
    expect(find.text('100%'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
