import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/ui_lang.dart';
import 'package:polish_universe/embed.dart';
import 'package:polish_universe/screens/ui_lang_select_screen.dart';
import 'package:polish_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 답이 오지 않는 망 — 연결이 끝나지 않는다.
class _Hang extends HttpOverrides {
  int asked = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) => _HangClient(this);
}

class _HangClient implements HttpClient {
  final _Hang o;
  _HangClient(this.o);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) {
    o.asked++;
    return Completer<HttpClientRequest>().future;
  }

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 켤 때 서버가 답하지 않아도 첫 화면은 바로 그려진다(2026-12-25).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('시작 화면은 아무 준비 없이 그려진다', (t) async {
    await t.pumpWidget(const BootScreen());
    expect(find.text('Polski'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  test('서버 원고는 3초까지만 기다린다', () => expect(ScriptSync.startupWait, const Duration(seconds: 3)));

  testWidgets('시작 일이 끝나면 시작 화면에서 다음 화면으로 넘어간다', (t) async {
    UiLang.chosen = false; // 첫 실행
    final st = ValueNotifier<bool?>(null);
    await t.pumpWidget(PolishUniverseApp(startup: st));
    expect(find.byType(BootScreen), findsOneWidget);
    st.value = false;
    await t.pump();
    expect(find.byType(BootScreen), findsNothing);
    expect(find.byType(UiLangSelectScreen), findsOneWidget);
  });

  testWidgets('통합 앱(embedded): 서버가 답하지 않아도 embedInit 이 돌아오고 시작 화면이 뜬다', (t) async {
    final dir = Directory.systemTemp.createTempSync('pl_startup');
    addTearDown(() => dir.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({});
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    final hang = _Hang();
    final old = HttpOverrides.current;
    HttpOverrides.global = hang;
    addTearDown(() => HttpOverrides.global = old);
    await t.runAsync(() async {
      await embedInit().timeout(const Duration(seconds: 3)); // 기다리면 여기서 시간 초과로 실패
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    expect(embedded, isTrue);
    expect(hang.asked, greaterThan(0)); // 서버 확인은 뒤에서 돌고 있다
    await t.pumpWidget(embedApp(onSwitchLanguage: () {}));
    expect(find.byType(BootScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
