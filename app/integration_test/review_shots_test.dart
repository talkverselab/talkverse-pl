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
    await shot(t, '01_home_ko');
    await tab(t, '학습', '02_tab_study_ko');
    await tab(t, '진행', '03_tab_progress_ko');
    await tab(t, '프로필', '04_tab_profile_ko');
    await tab(t, '홈', '05_home_back_ko');

    await open(t, '06_l0_sentences_ko', const L0CourseScreen());
    await open(t, '07_dialogue_list_ko', const DialogueHomeScreen());
    await open(t, '08_dialogue_old_ko', DialogueScreen(dialogue: oldEp));
    await open(t, '09_dialogue_new_ko', DialogueScreen(dialogue: newEp));
    if (newFree != null) await open(t, '09b_dialogue_new_free_ko', DialogueScreen(dialogue: newFree));
    await open(t, '10_word_list_ko', const WordFreqScreen());
    await open(t, '11_word_card_ko', const WordFlashcardScreen());
    await open(t, '12_alphabet_ko', const AlphabetScreen());
    await open(t, '13_sense_ko', const SenseCourseScreen());
    await open(t, '14_grammar_ko', const GrammarHubScreen());
    await open(t, '16_speaking_ko', const SpeakingPracticeScreen());
    await open(t, '17_ui_lang_ko', const UiLangSelectScreen());
    await paywall(t, '18_paywall_top_ko', '18b_paywall_bottom_ko');
    await open(t, '19_locked_episode_ko', DialogueScreen(dialogue: locked));
    await open(t, '20_login_ko', const LoginScreen());
    await open(t, '20a_first_run_download_ko', const SyncScreen(next: UiLangSelectScreen(first: true)));
    await open(t, '20b_first_run_ko', const UiLangSelectScreen(first: true));

    await UiLang.set('en');
    await wait(t, 3000);
    await shot(t, '21_home_en');
    await open(t, '22_dialogue_list_en', const DialogueHomeScreen());
    await open(t, '23_dialogue_old_en', DialogueScreen(dialogue: oldEp));
    await open(t, '24_dialogue_new_en', DialogueScreen(dialogue: newEp));
    await open(t, '25_word_list_en', const WordFreqScreen());
    await paywall(t, '26_paywall_top_en', '26b_paywall_bottom_en');
    await open(t, '27_locked_episode_en', DialogueScreen(dialogue: locked));
    await open(t, '28_word_card_en', const WordFlashcardScreen());
    await open(t, '29_grammar_en', const GrammarHubScreen());
    await open(t, '30_sense_en', const SenseCourseScreen());
    await open(t, '31_l0_sentences_en', const L0CourseScreen());
    await open(t, '32_login_en', const LoginScreen());
    await tab(t, 'Study', '33_tab_study_en');
    await tab(t, 'Progress', '34a_tab_progress_en');
    await tab(t, 'Profile', '34_tab_profile_en');
    if (newFree != null) await open(t, '35_dialogue_new_free_en', DialogueScreen(dialogue: newFree));
    await open(t, '36_alphabet_en', const AlphabetScreen());
    await UiLang.set('ko');
    await wait(t, 1000);
  });
}
