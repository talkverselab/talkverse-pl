import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:polish_universe/screens/curriculum_screen.dart';
import 'package:polish_universe/services/curriculum_catalog.dart';
import 'package:polish_universe/services/curriculum_service.dart';
import 'package:polish_universe/services/dialogue_service.dart';

Dialogue _d(String id, String island, int n) => Dialogue.fromJson({
      'id': id,
      'region': 'R1',
      'island': island,
      'turns': [
        for (var i = 1; i <= n; i++) {'num': i, 'speaker': i.isOdd ? 'A' : 'B', 'es': 'To $id$i', 'ko': '뜻$id$i'}  // 2글자 낱말만 → 빈칸 없이 뜻 고르기만(일본어 기준 테스트와 같게)
      ],
    });

void main() {
  group('점수 80% 경계', () {
    test('소수점 버림', () {
      expect(scorePercent(7, 9), 77);
      expect(scorePercent(2, 3), 66);
      expect(scorePercent(0, 0), 0);
    });
    test('80% 이상만 통과', () {
      expect(isPass(8, 10), isTrue);
      expect(isPass(79, 100), isFalse);
      expect(isPass(4, 5), isTrue);
      expect(isPass(23, 29), isFalse); // 79.3 → 79
      expect(isPass(24, 30), isTrue);
    });
    test('시험 기록 — 통과면 편 통과, 아니면 틀린 편 연습 다시', () {
      final st = CurriculumState(course: Course('c', ['a', 'b'], practiced: ['a', 'b']));
      expect(st.recordExam(7, 10, {'b'}, '2026-11-22'), isFalse);
      expect(st.course!.practiced, ['a']);
      expect(st.passedDialogues, isEmpty);
      st.course!.practiced.add('b');
      expect(st.recordExam(8, 10, {}, '2026-11-23'), isTrue);
      expect(st.course!.passedAt, '2026-11-23');
      expect(st.passedDialogues, ['a', 'b']);
      expect(st.course!.examScores, [70, 80]);
    });
  });

  group('간격 반복 날짜', () {
    test('1일 → 3일 → 7일 → 졸업', () {
      final st = CurriculumState();
      st.enqueue('x#1', '2026-11-22');
      expect(st.review.single.due, '2026-11-23');
      st.grade('x#1', true, '2026-11-23');
      expect(st.review.single.due, '2026-11-26');
      st.grade('x#1', true, '2026-11-26');
      expect(st.review.single.due, '2026-12-03');
      st.grade('x#1', true, '2026-12-03');
      expect(st.review, isEmpty);
    });
    test('틀리면 1일 뒤 처음 간격으로', () {
      final st = CurriculumState();
      st.enqueue('x#1', '2026-11-22');
      st.grade('x#1', true, '2026-11-23');
      st.grade('x#1', false, '2026-11-26');
      expect(st.review.single.step, 0);
      expect(st.review.single.due, '2026-11-27');
    });
    test('달·해 넘김', () {
      expect(addDays('2026-12-30', 3), '2027-01-02');
      expect(addDays('2028-02-28', 1), '2028-02-29');
    });
  });

  group('하루 분량·연속', () {
    test('새 편 목표를 채우고 복습이 없으면 끝, 연속 일수', () {
      final st = CurriculumState(dailyGoal: 1, course: Course('c', ['a', 'b']));
      expect(st.dayDone('2026-11-22'), isFalse);
      st.markPracticed('a', [1, 2], '2026-11-22');
      expect(st.dayDone('2026-11-22'), isTrue);
      expect(st.streakShown('2026-11-22'), 1);
      // 다음 날: 복습 2줄 + 새 편 1
      expect(st.dueReview('2026-11-23').length, 2);
      st.grade('a#1', true, '2026-11-23');
      st.grade('a#2', true, '2026-11-23');
      st.markPracticed('b', [1], '2026-11-23');
      expect(st.todayReview, 2);
      expect(st.streakShown('2026-11-23'), 2);
      expect(st.streakShown('2026-11-25'), 0);
    });
    test('저장 형식 왕복', () {
      final st = CurriculumState(level: 'R1', course: Course('c', ['a']));
      st.markPracticed('a', [1], '2026-11-22');
      final back = CurriculumState.fromJson(st.toJson());
      expect(back.toJson(), st.toJson());
      expect(st.toJson().keys, containsAll(['level', 'dailyGoal', 'course', 'passedDialogues', 'review', 'streak']));
    });
  });

  group('문제·추천', () {
    test('편마다 줄 수만큼, 최대 10, 보기 4개 중 정답 1', () {
      final a = _d('a', 'friends', 12), b = _d('b', 'life', 4);
      final qs = buildQuestions(a, limit: 10, pool: [b]);
      expect(qs.length, 10);
      for (final q in qs) {
        expect(q.choices.length, 4);
        expect(q.choices.toSet().length, 4);
        expect(q.choices[q.answer], '뜻a${q.turn}');
      }
      expect(buildQuestions(b, limit: 10, pool: [a]).length, 4);
    });
    test('폴란드어: 낱말 표면형이 없으면 띄어쓰기 낱말로 빈칸(자리 표시 제외)', () {
      Dialogue pl(String id) => Dialogue.fromJson({
            'id': id,
            'island': 'life',
            'turns': [
              for (var i = 1; i <= 6; i++) {'num': i, 'speaker': 'A', 'es': 'Cześć {name}, kupiłem chleb$i dzisiaj$id', 'ko': '뜻$id$i'}
            ],
          });
      final qs = buildQuestions(pl('a'), limit: 6, pool: [pl('b'), pl('c')]);
      final blanks = qs.where((q) => q.kind == 'blank').toList();
      expect(blanks, isNotEmpty);
      for (final q in blanks) {
        expect(q.prompt.contains('＿＿'), isTrue);
        expect(q.choices.any((c) => c == 'name'), isFalse);
        expect(q.choices.toSet().length, 4);
      }
    });
    test('시험 문제 수: 편당 최소 3, 전체 최대 30', () {
      expect(examPerDialogue(3), 10);
      expect(examPerDialogue(5), 6);
      expect(examPerDialogue(10), 3);
    });
    test('추천 = 안 한 편, 주제 겹치지 않게', () {
      final list = [_d('f1', 'friends', 2), _d('f2', 'friends', 2), _d('l1', 'life', 2), _d('w1', 'work', 2)];
      final r = recommend(list, {'l1'}, {}, 3);
      expect(r, ['f1', 'w1', 'f2']);
    });
  });

  testWidgets('시험 화면 — 고르고 결과까지', (t) async {
    final a = _d('a', 'friends', 5);
    final qs = buildQuestions(a, limit: 2);
    await t.pumpWidget(MaterialApp(home: CurriculumQuizScreen(title: 'T', questions: qs, mode: QuizMode.exam)));
    for (var i = 0; i < 2; i++) {
      await t.tap(find.text(qs[i].choices[qs[i].answer]));
      await t.pump();
      await t.tap(find.byType(FilledButton).last);
      await t.pump();
    }
    expect(find.textContaining('100'), findsOneWidget);
  });

  testWidgets('커리큘럼 화면: 레벨 → 추천으로 채우기, 폰 폭·300 칸에서 넘치지 않음', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(300, 900);
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const CurriculumScreen()));
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump();
    }
    expect(find.text('단계를 골라요'), findsOneWidget); // §12 단계 모드
    await t.tap(find.text('1단계')); // §12: 단계(묶음 curriculum_pl.json)
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    await t.tap(find.text('추천으로 채우기'));
    await t.pump();
    expect(find.text('5/5편으로 코스 시작'), findsOneWidget);
    for (final w in [300.0, 390.0, 744.0]) {
      t.view.physicalSize = Size(w, 900);
      await t.pump();
      expect(t.takeException(), isNull);
    }
  });

  group('단계 목록(§12)', () {
    test('JSON 읽기 · 앱에 없는 편 건너뜀 · 편 0개 단계 숨김', () {
      final raw = '{"rev":3,"stages":[{"n":2,"title":"2단계","dialogueIds":["x"]},{"n":1,"title":"1단계","dialogueIds":["a","zz"]}]}';
      final p = CurriculumCatalog.parse(raw)!;
      expect(p.$1, 3);
      expect(p.$2.map((s) => s.n), [1, 2]);
      final cat = CurriculumCatalog.instance
        ..reset()
        ..stages = p.$2;
      final vis = cat.visible((id) => id == 'a');
      expect(vis.map((s) => s.n), [1]);
      expect(vis.single.dialogueIds, ['a']);
      expect(CurriculumCatalog.parse('not json'), isNull);
    });
    test('단계 JSON 의 pick·pass·daily 를 읽고, 없으면 기본값', () {
      final p = CurriculumCatalog.parse('{"rev":1,"stages":[{"n":1,"dialogueIds":["a"],"pick":[2,4],"pass":70,"daily":{"light":2,"normal":3,"focus":5}},{"n":2,"dialogueIds":["b"]}]}')!;
      expect(p.$2[0].pick, [2, 4]);
      expect(p.$2[0].pass, 70);
      expect(p.$2[0].daily, {'light': 2, 'normal': 3, 'focus': 5});
      expect(p.$2[1].pick, [3, 5, 10]);
      expect(p.$2[1].pass, 80);
      expect(p.$2[1].daily, {'light': 1, 'normal': 2, 'focus': 3});
      // 통과 점수·하루 새 편이 상태에 쓰임
      final st = CurriculumState(course: Course('c', ['a']))
        ..passPercent = 70
        ..dailyNew = {1: 2, 2: 3, 3: 5};
      expect(st.newLeft('2026-11-23'), 3); // 보통 = 3
      expect(st.recordExam(7, 10, {}, '2026-11-23'), isTrue); // 70점 통과
    });
    test('옛 R 레벨 → 단계(R0·R1 → 1, R2 → 2 … R5 → 5)', () {
      expect(['R0', 'R1', 'R2', 'R3', 'R4', 'R5'].map(CurriculumCatalog.stageOfLegacy), ['1', '1', '2', '3', '4', '5']);
      expect(CurriculumCatalog.stageOfLegacy('3'), '3');
    });
    test('서버 rev 가 더 크면 바꿔 씀, 같거나 작으면 그대로', () async {
      SharedPreferences.setMockInitialValues({});
      final cat = CurriculumCatalog.instance
        ..reset()
        ..rev = 1
        ..stages = CurriculumCatalog.parse('{"rev":1,"stages":[{"n":1,"dialogueIds":["a"]}]}')!.$2;
      cat.fetch = (_) async => '{"rev":1,"stages":[{"n":1,"dialogueIds":["b"]}]}';
      expect(await cat.refresh(), isFalse);
      cat.fetch = (_) async => '{"rev":2,"stages":[{"n":1,"dialogueIds":["b"]},{"n":2,"dialogueIds":["c"]}]}';
      expect(await cat.refresh(), isTrue);
      expect(cat.stages.length, 2);
      cat.fetch = (_) async => null; // 서버 못 받음
      expect(await cat.refresh(), isFalse);
      expect(cat.rev, 2);
      cat
        ..fetch = null
        ..reset();
    });
    test('저장: 단계는 문자열로(읽을 때는 숫자도 받음), 옛 R 도 글자로', () {
      expect(CurriculumState(level: '2').toJson()['level'], '2');
      expect(CurriculumState.fromJson({'level': 2}).level, '2');
      expect(CurriculumState(level: 'R1').toJson()['level'], 'R1');
    });
  });
}
