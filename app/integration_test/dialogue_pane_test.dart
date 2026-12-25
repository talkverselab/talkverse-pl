// 아이패드 두 화면 + 만화책 읽기형 회화 확인용 스크린샷 흐름 — 2026-11-02(일본어앱·인도네시아어앱 dialogue_pane_test 를 옮김).
// 실행: python3 tools/pane_shots.py <아이패드 UDID> <출력폴더> integration_test/dialogue_pane_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/screens/word_freq_screen.dart';
import 'package:integration_test/integration_test.dart';
import 'package:polish_universe/core/l10n.dart';
import 'package:polish_universe/data/db/app_database.dart';
import 'package:polish_universe/data/db/seed_loader.dart';
import 'package:polish_universe/embed.dart';
import 'package:polish_universe/services/achievement_service.dart';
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
    await wait(t, 2000);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 3000);
  }

  Finder rail(String label) => find.descendant(of: find.byType(NavigationRail), matching: find.text(label));

  testWidgets('dialogue pane', timeout: const Timeout(Duration(minutes: 10)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await UiLang.set('ko'); // 화면 언어 고르기 화면을 건너뛴다
    await LearnerPrefs.load();
    await AchievementService.instance.load();
    await t.pumpWidget(const PolishUniverseApp(startup: AlwaysStoppedAnimation(false)));
    await wait(t, 1500);
    await shot(t, '01_home_wide');

    await t.ensureVisible(find.text('Rozmowa'));
    await wait(t, 500);
    await t.tap(find.text('Rozmowa'));
    await wait(t, 2500);
    await shot(t, '02_dialogue_home_right');

    await t.tap(find.text('친구').first);
    await wait(t, 1200);
    await shot(t, '03_topic_list');

    await t.tap(find.text('첫 만남').last); // 홈 「오늘의 학습」 카드 말고 오른쪽 칸 편 목록
    await wait(t, 1500);
    await shot(t, '04_reader');

    await t.tap(find.text('재생').first);
    await wait(t, 6000);
    await shot(t, '05_reader_playing');

    await t.tap(find.byTooltip('그림 카드(글자 없이)'));
    await wait(t, 1500);
    await shot(t, '06_card_front');
    await t.tap(find.text('탭해서 확인'));
    await wait(t, 800);
    await shot(t, '07_card_back');
    await t.pageBack();
    await wait(t, 1200);

    await t.tap(rail('진행'));
    await wait(t, 1500);
    await shot(t, '08_progress_achievements');

    await t.tap(rail('프로필'));
    await wait(t, 1500);
    await shot(t, '09_profile');

    // 2026-11-07 단어·메뉴 개편
    await t.tap(rail('앱 소개'));
    await wait(t, 1500);
    await shot(t, '10_about');

    await t.pageBack(); // 앱 소개는 전체 화면이라 레일이 가려진다
    await wait(t, 800);
    await t.tap(rail('홈'));
    await wait(t, 1200);
    await t.ensureVisible(find.text('R1~R5'));
    await wait(t, 500);
    await shot(t, '11_home_menu');
    await t.tap(find.text('R1~R5'));
    await wait(t, 3000);
    await shot(t, '12_cliff_words');
    await t.tap(find.textContaining('회화 단어 포함'));
    await wait(t, 800);
    final wfs = find.byType(WordFreqScreen);
    final conv = find.descendant(of: wfs, matching: find.text('회화'));
    await t.dragUntilVisible(conv, find.descendant(of: wfs, matching: find.byType(ListView)).first, const Offset(-200, 0)); // 칩 목록 끝(왼쪽 메뉴 「회화」 타일과 구분)
    await t.tap(conv.last);
    await wait(t, 1500);
    await shot(t, '13_cliff_conv');

    // 문자와 발음(2026-11-08)
    await t.ensureVisible(find.text('Alfabet i wymowa'));
    await wait(t, 800);
    await t.tap(find.text('Alfabet i wymowa'));
    await wait(t, 1500);
    await shot(t, '14_alphabet');
    await t.tap(find.text('A a'));
    await wait(t, 2500);
    await shot(t, '15_sheet_vowel');
    await t.tapAt(const Offset(600, 200)); // 넓은 화면은 시트가 오른쪽 칸 안에 열린다
    await wait(t, 800);
    await t.tap(find.text('자음 23'));
    await wait(t, 600);
    await t.tap(find.text('Ł ł'));
    await wait(t, 1500);
    await t.tap(find.text('자음 조음 위치 그림 보기'));
    await wait(t, 1200);
    await shot(t, '16_sheet_consonant');
  });
}
