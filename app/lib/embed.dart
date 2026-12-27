import 'core/display_feature_inset.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'services/curriculum_catalog.dart';

import 'core/theme.dart';
import 'data/db/app_database.dart';
import 'data/db/seed_loader.dart';
import 'screens/ui_lang_select_screen.dart';
import 'screens/main_screen.dart';
import 'screens/sync_screen.dart';
import 'services/content_sync.dart';
import 'services/recorded_audio.dart';
import 'services/ko_reading.dart';
import 'core/l10n.dart';
import 'data/account.dart';
import 'data/purchase.dart';
import 'services/achievement_service.dart';
import 'services/learner_prefs.dart';
import 'services/script_sync.dart';
import 'services/usage.dart';

import 'core/embed_env.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse, com.talkverse.app) 연결점 — 2026-11-09 `~/talkverse/talkverse-app/EMBED_GUIDE.md`.
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp(...))`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
bool _inited = false;

/// 시작 일의 결과 — null 이면 아직 하는 중(시작 화면), 끝나면 그림 내려받기 화면을 먼저 띄울지.
final ValueNotifier<bool?> _startup = ValueNotifier(null);

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화(화면 방향·runApp 제외). 여러 번 불러도 한 번만 한다. 기기 안 설정만 읽고 돌아오며, 오래 걸리는 일은 뒤에서 돈다.
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;

  WidgetsFlutterBinding.ensureInitialized();
  appDb = AppDatabase();
  await KoReadingPrefs.load();
  await UiLang.init(); // 화면 언어(22개) — 번역 묶음은 앱 안 것부터, 서버 판은 _startupWork 의 ScriptSync 뒤 다시 읽는다
  await LearnerPrefs.load();
  await AchievementService.instance.load();
  Purchase.ownStream = standalone; // 통합 앱이면 공용 결제가 구매 스트림을 넘겨준다
  await CurriculumCatalog.instance.ensureLoaded(); // 잠금 경계(무료 단계·스텝·급)도 이 JSON 에서(PAYWALL_SPEC)
  Account.load(); // 저장된 로그인 표시 + 뒤에서 토큰 갱신(기다리지 않음) — Talkverse ID, 로그인은 선택
  Usage.init().ignore(); // 화면 열람 기록(환불 규정의 열람률) — 실패해도 앱에는 영향 없음
  // 가격표 = ~/talkverse/PRICING.md(사용자 확정 2026-11-09) — 앱 할인가(30%)·앱 정가.
  Purchase.configure('pl', const [
    Plan('lang_pl_1m', 1, 3900, listKrw: 5500),
    Plan('lang_pl_3m', 3, 9000, listKrw: 12900),
    Plan('lang_pl_1y', 12, 19900, listKrw: 28500),
    Plan('lang_pl_life', 0, 65000, listKrw: 92900),
    Plan('all_1y', 12, 79000, listKrw: 112900, bundle: true),
    Plan('all_life', 0, 329000, listKrw: 469000, bundle: true),
  ]);
  await RecordedAudio.instance.init(); // 서버 녹음 목록(저장분 먼저, 새 목록은 뒤에서) — 없는 문장은 기기 음성
  _startupWork().then((v) => _startup.value = v); // 기다리지 않는다 — 첫 화면을 먼저 그린다(12-25)
}

/// 시간이 걸리는 시작 일 — 시작 화면이 떠 있는 동안 셋을 함께 한다. 하나가 실패해도 앱은 열린다.
/// 돌려주는 값 = 그림 내려받기 화면을 먼저 띄울지.
Future<bool> _startupWork() async {
  Future<void> seed() async {
    try {
      await SeedLoader(appDb).seedIfNeeded();
    } catch (e) {
      debugPrint('SeedLoader: $e');
    }
  }

  // 회화 원고 서버 판 확인 — 켤 때마다 무조건, 그림·음성 내려받기와 따로(일본어앱 빌드 114, 사용자 지시 2026-11-17·18).
  // startupWait 까지만 기다리고, 넘으면 앱을 열고 뒤에서 마저 받는다. 실패·오프라인이면 앱 안 원고.
  Future<void> script() async {
    final got = ScriptSync.instance.refresh().then((changed) async {
      if (changed) await UiLang.reload(); // 서버 판 번역 묶음이 왔으면 그것으로(늦게 와도)
    });
    try {
      await got.timeout(ScriptSync.startupWait);
    } catch (_) {}
  }

  // 그림(단어 그림·장면 컷) 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(사용자 지시 2026-11-04 공통)
  // 그림 목록 확인은 10초까지만(외부 리뷰 12-13 — 느린 망·오류에서 멈추지 않게). 넘거나 실패하면 그냥 연다.
  Future<bool> art() async {
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    final wide = v.physicalSize.shortestSide / v.devicePixelRatio >= 600;
    try {
      return await ContentSync.instance.init(large: wide, female: LearnerPrefs.isFemale).timeout(const Duration(seconds: 10));
    } catch (_) {
      return false;
    }
  }

  final (_, _, syncFirst) = await (seed(), script(), art()).wait;
  return syncFirst;
}

/// runApp 에 넘기는 위젯. [onSwitchLanguage] 가 있으면 설정 맨 위에 「다른 언어 배우기」.
/// [onOrientation] = 단독 앱이 화면 방향을 다시 계산할 때(통합 앱은 넘기지 않는다).
Widget embedApp({VoidCallback? onSwitchLanguage, void Function(double shortest)? onOrientation}) {
  switchLanguage = onSwitchLanguage;
  return PolishUniverseApp(startup: _startup, onOrientation: onOrientation);
}

class PolishUniverseApp extends StatelessWidget {
  /// 시작 일의 결과(null = 하는 중 → 시작 화면).
  final ValueListenable<bool?> startup;
  final void Function(double shortest)? onOrientation;
  const PolishUniverseApp({super.key, required this.startup, this.onOrientation});

  @override
  Widget build(BuildContext context) {
    // 표시 언어가 바뀌면 key 가 바뀌어 앱 전체가 새로 그려진다 (홈으로 돌아감).
    return ValueListenableBuilder<String>(
      valueListenable: UiLang.notifier,
      builder: (context, lang, _) => MaterialApp(
        key: ValueKey(lang),
        title: tr('폴란드어유니버스'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.light,
        // 아이폰 Dynamic Type·갤럭시 글자 크기 설정이 커도 타일이 깨지지 않게 1.2배까지만
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          if (onOrientation != null) WidgetsBinding.instance.addPostFrameCallback((_) => onOrientation!(mq.size.shortestSide));
          return MediaQuery(
            data: mq.copyWith(
              textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2),
            ),
            // 두 화면 기기(듀오) 가림·좌우 시스템 여백 — 모든 화면 공통(외부 리뷰 12-13, vi 와 같은 틀)
            child: DisplayFeatureInset(child: child ?? const SizedBox.shrink()),
          );
        },
        // 첫 실행 = 내려받기 → 화면 언어 → 홈(공통 12-08). 언어를 고르면 notifier 가 바뀌어 여기로 다시 온다
        home: ValueListenableBuilder<bool?>(
          valueListenable: startup,
          builder: (_, sync, _) => switch (sync) {
            null => const BootScreen(),
            true when !SyncScreen.passed => const SyncScreen(next: _AfterSync()),
            _ => const _AfterSync(),
          },
        ),
      ),
    );
  }
}

/// 시작 일을 하는 동안 바로 보이는 화면. 아무 준비(설정·번역) 없이도 그려진다 — 글자는 언어 이름만.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});
  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AppColors.washi,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Polski', style: TextStyle(inherit: false, fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.sumi)),
              SizedBox(height: 24),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.beni)),
            ]),
          ),
        ),
      );
}

/// 내려받기 다음 화면 — 화면 언어를 아직 안 골랐으면 고르기, 골랐으면 홈.
class _AfterSync extends StatelessWidget {
  const _AfterSync();
  @override
  Widget build(BuildContext context) => !UiLang.chosen ? const UiLangSelectScreen(first: true) : const MainScreen();
}
