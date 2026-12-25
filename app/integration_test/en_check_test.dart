// 심사 준비 화면 찍기(uk 12-08 공지) — 화면을 차례로 열고 `SHOT:<이름>` 을 찍는다. 캡처는 tools/pane_shots.py 가 한다.
// 실행: python3 tools/pane_shots.py <아이폰 UDID> <출력폴더> integration_test/review_shots_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:polish_universe/core/l10n.dart';
import 'package:polish_universe/data/db/app_database.dart';
import 'package:polish_universe/data/db/seed_loader.dart';
import 'package:polish_universe/data/entitlement.dart';
import 'package:polish_universe/embed.dart';
import 'package:polish_universe/screens/alphabet_screen.dart';
import 'package:polish_universe/screens/dialogue_screen.dart';
import 'package:polish_universe/screens/grammar_lesson_screen.dart';
import 'package:polish_universe/screens/l0_course_screen.dart';
import 'package:polish_universe/screens/login_screen.dart';
import 'package:polish_universe/screens/paywall_screen.dart';
import 'package:polish_universe/screens/sense_course_screen.dart';
import 'package:polish_universe/screens/speaking_practice_screen.dart';
import 'package:polish_universe/screens/ui_lang_select_screen.dart';
import 'package:polish_universe/screens/sync_screen.dart';
import 'package:polish_universe/screens/word_flashcard_screen.dart';
import 'package:polish_universe/screens/word_freq_screen.dart';
import 'package:polish_universe/services/achievement_service.dart';
import 'package:polish_universe/services/dialogue_service.dart';
import 'package:polish_universe/services/learner_prefs.dart';

import 'package:polish_universe/screens/curriculum_screen.dart';
import 'package:polish_universe/services/pl_phonetics.dart';
import 'package:polish_universe/widgets/letter_sound_sheet.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2500);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2500);
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> open(WidgetTester t, String name, Widget screen) async {
    try {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => screen));
      await shot(t, name);
    } catch (e) {
      // ignore: avoid_print
      print('SKIP:$name $e');
    }
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  // 이용권은 앱에서처럼 시트로 열고(전체 화면으로 열면 바탕이 검다) 위·아래 두 장
  Future<void> paywall(WidgetTester t, String top, String bottom) async {
    try {
      PaywallScreen.show(nav(t).context);
      await shot(t, top);
      final sc = find.descendant(of: find.byType(PaywallScreen), matching: find.byType(SingleChildScrollView));
      if (sc.evaluate().isNotEmpty) {
        await t.drag(sc.first, const Offset(0, -1400));
        await shot(t, bottom);
      }
    } catch (e) {
      // ignore: avoid_print
      print('SKIP:$top $e');
    }
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  Future<void> tab(WidgetTester t, String label, String name) async {
    final f = find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
    if (f.evaluate().isEmpty) {
      // ignore: avoid_print
      print('SKIP:$name no tab $label');
      return;
    }
    await t.tap(f.first);
    await shot(t, name);
  }

  testWidgets('review shots', timeout: const Timeout(Duration(minutes: 20)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await UiLang.set('ko');
    await LearnerPrefs.load();
    await AchievementService.instance.load();
    await DialogueService.instance.ensureLoaded();
    final svc = DialogueService.instance;
    final oldEp = svc.byId('r0_friends_a1')!; // 장면 그림 있는 편
    final newEp = svc.byId('r1_friends_n01')!; // 12-03 새 회화
    final newFree = svc.all.where((d) => RegExp(r'_n\d+$').hasMatch(d.id) && !Entitlement.dialogueLocked(d.id, d.region, d.free)).firstOrNull; // 열려 있는 새 회화(대사 화면)
    final locked = svc.all.firstWhere((d) => Entitlement.dialogueLocked(d.id, d.region, d.free));

    await t.pumpWidget(const PolishUniverseApp(startup: AlwaysStoppedAnimation(false)));
    await wait(t, 3000);
    await UiLang.set('en');
    await wait(t, 2000);
    await open(t, 'en1_sense_list', const SenseCourseScreen());
    await open(t, 'en2_sense_lesson', const SenseLessonScreen(index: 0));
    await open(t, 'en3_curriculum', const CurriculumScreen());
    await open(t, 'en4_alphabet', const AlphabetScreen());
    try {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => const AlphabetScreen()));
      await wait(t, 1500);
      showLetterSoundSheet(nav(t).context, sound: plSounds.firstWhere((s) => s.letter == 'ó'), color: Colors.red);
      await shot(t, 'en5_letter_sheet');
      showLetterSoundSheet(nav(t).context, sound: plSounds.firstWhere((s) => s.letter == 'dz'), color: Colors.red);
      await shot(t, 'en6_letter_sheet_dz');
    } catch (e) {
      print('SKIP:sheet $e');
    }
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
    final steps = await GrammarLesson.loadAll();
    if (steps.isNotEmpty) await open(t, 'en7_grammar_lesson', GrammarLessonScreen(lesson: steps.first));
  });
}
