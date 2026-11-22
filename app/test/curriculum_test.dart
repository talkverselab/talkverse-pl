import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/services/curriculum.dart';

void main() {
  test('점수 80% 경계 — 소수점 버림', () {
    expect(Curriculum.score(8, 10), 80);
    expect(Curriculum.passed(Curriculum.score(8, 10)), isTrue);
    expect(Curriculum.score(23, 29), 79); // 79.3 → 79
    expect(Curriculum.passed(Curriculum.score(23, 29)), isFalse);
    expect(Curriculum.score(24, 30), 80);
    expect(Curriculum.score(0, 0), 0);
  });

  test('간격 반복 1 → 3 → 7일, 틀리면 1일로, 7일 단계를 맞히면 졸업', () {
    final r0 = Curriculum.enqueue('a#1', '2026-11-30');
    expect(r0.due, '2026-12-01');
    expect(r0.step, 0);
    final r1 = Curriculum.answerReview(r0, true, '2026-12-01')!;
    expect((r1.due, r1.step), ('2026-12-04', 1));
    final r2 = Curriculum.answerReview(r1, true, '2026-12-04')!;
    expect((r2.due, r2.step), ('2026-12-11', 2));
    expect(Curriculum.answerReview(r2, true, '2026-12-11'), isNull);
    final back = Curriculum.answerReview(r2, false, '2026-12-11')!;
    expect((back.due, back.step), ('2026-12-12', 0));
    expect(Curriculum.dueReviews([r0, r1], '2026-12-01').map((e) => e.lineId), ['a#1']);
  });

  test('연속 일수와 시험 문제 수', () {
    final s = CurriculumState();
    Curriculum.markDayDone(s, '2026-11-22');
    Curriculum.markDayDone(s, '2026-11-23');
    Curriculum.markDayDone(s, '2026-11-23');
    expect(s.streakCount, 2);
    Curriculum.markDayDone(s, '2026-11-25');
    expect(s.streakCount, 1);
    expect(Curriculum.examPerDialogue(10), 3);
    expect(Curriculum.examPerDialogue(5), 6);
    expect(Curriculum.examPerDialogue(3), 10);
  });

  test('저장 형식 왕복(curriculum_v1)', () {
    final s = CurriculumState(level: 'R1', course: CurriculumCourse(id: 'c', dialogueIds: ['x', 'y'], practiced: ['x'], examScores: [70]))
      ..review.add(Curriculum.enqueue('x#2', '2026-11-22'));
    final back = CurriculumState.fromJson(s.toJson());
    expect(back.level, 'R1');
    expect(back.course!.dialogueIds, ['x', 'y']);
    expect(back.course!.examScores, [70]);
    expect(back.review.single.lineId, 'x#2');
    expect(s.toJson().keys, containsAll(['level', 'dailyGoal', 'course', 'passedDialogues', 'review', 'streak']));
  });
}
