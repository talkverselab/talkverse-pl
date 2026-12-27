import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/embed_env.dart' as env;
import 'package:polish_universe/screens/sync_screen.dart';
import 'package:polish_universe/services/content_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱의 서버 주소를 이 시험의 로컬 서버로 돌린다.
class _ToLocal extends HttpOverrides {
  final int port;
  _ToLocal(this.port);
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(super.createHttpClient(context), port);
}

class _Client implements HttpClient {
  final HttpClient real;
  final int port;
  _Client(this.real, this.port);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => real.getUrl(Uri(scheme: 'http', host: '127.0.0.1', port: port, path: url.path, query: url.hasQuery ? url.query : null));
  @override
  void close({bool force = false}) => real.close(force: force);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 그림은 「지금 받기」를 누르기 전에는 받지 않고, 「나중에」는 정말 멈추며, 설정에서 이어 받는다(사용자 지시 2026-12-25). 통합 앱 방식(embedded)으로 돈다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('묻기 전에는 안 받음 → 나중에 = 멈춤·다시 안 물음 → 설정에서 받다 멈추고 이어 받기', (t) async {
    env.embedded = true;
    addTearDown(() => env.embedded = false);
    final dir = Directory.systemTemp.createTempSync('pl_consent');
    addTearDown(() => dir.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);

    const total = 40; // 그림 38 · 소리 2(학습자 성별판만)
    var images = 0;
    var gate = Completer<void>();
    final server = (await t.runAsync(() => HttpServer.bind('127.0.0.1', 0)))!;
    await t.runAsync(() async => server.listen((r) async {
      if (r.uri.path.endsWith('/scene/manifest')) {
        r.response.write('{"items":[]}');
      } else if (r.uri.path.endsWith('/audio/manifest')) {
        r.response.write(json.encode({'items': [for (final v in ['m', 'f']) for (var i = 0; i < 2; i++) {'key': 'audio/pl/e/${i}_$v.mp4?v=a', 'voice': v, 'episode': 'e', 'turn': i, 'ms': 1, 'text': 't$i'}]}));
      } else if (r.uri.path.endsWith('/manifest')) {
        r.response.write(json.encode({'items': [for (var i = 0; i < total - 2; i++) {'key_512': 'words/$i.jpg?v=a'}]}));
      } else {
        images++;
        await gate.future;
        r.response.write('x');
      }
      await r.response.close();
    }));
    addTearDown(() => t.runAsync(() => server.close(force: true)));
    final old = HttpOverrides.current;
    HttpOverrides.global = _ToLocal(server.port);
    addTearDown(() => HttpOverrides.global = old);
    // [until] 이 될 때까지 더 기다린다(15초까지) — 컴퓨터가 바쁘면 정한 시간만으로는 모자란다.
    Future<void> settle([int ms = 300, bool Function()? until]) async {
      final sw = Stopwatch()..start();
      do {
        await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
      } while (until != null && !until() && sw.elapsed.inSeconds < 15);
    }

    final sync = ContentSync.instance;
    expect(await t.runAsync(sync.init), isTrue); // 처음 = 물어야 한다
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Text('HOME'))));
    await settle(300, () => find.text('그림 38장 · 소리 2개 · 약 1MB').evaluate().isNotEmpty && images == 0);
    expect(find.text('그림 38장 · 소리 2개 · 약 1MB'), findsOneWidget);
    expect(images, 0, reason: '누르기 전에는 받지 않는다');

    await t.runAsync(() => t.tap(find.text('나중에')));
    await settle(300, () => find.text('HOME').evaluate().isNotEmpty && images == 0);
    expect(find.text('HOME'), findsOneWidget);
    expect(images, 0);
    expect(await t.runAsync(sync.init), isFalse, reason: '같은 그림이면 다시 묻지 않는다');

    // 설정에서 열어 받다가 그만두면 멈춘다
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(MaterialApp(key: UniqueKey(), navigatorKey: nav, home: const Text('SET')));
    unawaited(nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
    await settle(300, () => find.text('지금 받기').evaluate().isNotEmpty);
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    await settle(300, () => images == 6);
    expect(images, 6); // 한 번에 여섯 장
    await t.runAsync(() => t.tap(find.text('닫기')));
    await settle();
    // 앞 받기가 아직 멈추는 중일 때 다시 받기 → 또 멈춤: 마지막에 누른 대로 멈춰 있어야 한다
    unawaited(nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
    await settle(300, () => find.text('지금 받기').evaluate().isNotEmpty);
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    await settle();
    nav.currentState!.pop(); // 뒤로 가기도 멈춤
    await settle();
    gate.complete();
    await settle(600, () => find.text('SET').evaluate().isNotEmpty && images == 6 && sync.missing == total - 6);
    expect(find.text('SET'), findsOneWidget);
    expect(images, 6, reason: '그만두면 더 받지 않는다');
    expect(sync.missing, total - 6);

    // 멈추는 중에 다시 열어 받으면 「받지 못했습니다」 없이 이어진다
    gate = Completer<void>();
    unawaited(nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
    await settle(300, () => find.text('지금 받기').evaluate().isNotEmpty);
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    await settle(300, () => images == 12);
    expect(images, 12);
    nav.currentState!.pop();
    unawaited(nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100)); // 앞 화면이 아직 사라지는 중
    await t.runAsync(() => t.tap(find.text('지금 받기').last));
    await settle();
    final rest = Completer<void>();
    final first = gate;
    gate = rest;
    first.complete();
    await settle(600, () => images == 18);
    expect(images, 18, reason: '새로 받기가 이어진다');
    expect(find.textContaining('받지 못했어요'), findsNothing);
    await t.runAsync(() => t.tap(find.text('닫기')));
    await settle();
    rest.complete();
    await settle(600, () => images == 18 && sync.missing == total - 18);
    expect(images, 18);
    expect(sync.missing, total - 18);

    // 이어 받으면 나머지만 받고 저절로 닫힌다
    gate = Completer<void>()..complete();
    unawaited(nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
    await settle(300, () => find.textContaining('그림 20장 · 소리 2개').evaluate().isNotEmpty);
    expect(find.textContaining('그림 20장 · 소리 2개'), findsOneWidget);
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    for (var i = 0; i < 20 && sync.missing > 0; i++) {
      await settle(200);
    }
    await settle(300, () => sync.missing == 0 && images == total && find.text('SET').evaluate().isNotEmpty);
    expect(sync.missing, 0);
    expect(images, total);
    expect(find.text('SET'), findsOneWidget);
    expect(find.byType(SyncScreen), findsNothing);
  });

  test('새 문구는 화면 언어 21개에 모두 있다', () {
    final src = File('lib/screens/sync_screen.dart').readAsStringSync();
    const extra = ['그림 {0}장 · 소리 {1}개 · 약 {2}MB', '{0}개를 받지 못했어요.', '그림과 소리 내려받기', '그림과 소리를 받는 중', '닫기', '앱 열기', '그만 받고 앱 열기'];
    final keys = {...extra, for (final m in RegExp(r"tr\('([^']+)'\)").allMatches(src)) m[1]!};
    final files = Directory('assets/data/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
    expect(files.length, 21);
    for (final f in files) {
      final s = (json.decode(f.readAsStringSync()) as Map)['s'] as Map;
      expect([for (final k in keys) if (s[k] == null && k != '폴란드어유니버스') k], isEmpty, reason: f.path);
    }
  });
}
