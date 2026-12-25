import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/screens/dialogue_screen.dart';
import 'package:polish_universe/services/dialogue_service.dart';
import 'package:polish_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 서버 원고가 앱을 연 뒤에 늦게 와도, 열려 있는 회화 목록에 바로 보인다(2026-12-25).
void main() {
  testWidgets('늦게 온 새 편이 열려 있는 목록에 나타난다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('late_script');
    addTearDown(() => dir.deleteSync(recursive: true));
    final src = File('assets/data/dialogues/R1/friends/tv_01.json').readAsStringSync();
    final j = json.decode(src) as Map<String, dynamic>;
    j['id'] = 'late_new';
    j['title'] = 'LATE';
    j['title_ko'] = 'LATE';
    final body = json.encode(j);
    const path = 'dialogues/R1/friends/late_new.json';
    final gate = Completer<void>();
    ScriptSync.instance = ScriptSync.forTest(
      dir: dir,
      baseline: {'rev': 1, 'files': <String, String>{}},
      fetch: (url) async {
        await gate.future;
        return url.endsWith('/index.json')
            ? json.encode({'rev': 2, 'files': {path: sha1.convert(utf8.encode(body)).toString().substring(0, 12)}})
            : body;
      },
    );
    final svc = DialogueService.instance;
    await t.runAsync(svc.ensureLoaded);
    final before = svc.essentials('R1').length;
    expect(before, greaterThan(0));
    t.view.physicalSize = const Size(1200, 9000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: DialogueListScreen(region: 'R1', island: null)));
    expect(find.textContaining('LATE'), findsNothing);
    await t.runAsync(() async {
      final changed = Completer<void>();
      svc.revision.addListener(() => changed.isCompleted ? null : changed.complete());
      gate.complete();
      await changed.future.timeout(const Duration(seconds: 20));
    });
    await t.pump();
    expect(svc.essentials('R1').length, before + 1);
    expect(find.textContaining('LATE'), findsWidgets);
    await t.pumpWidget(const SizedBox());
  });
}
