import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/services/grammar_content.dart';

String lesson(int n, String title, {int patterns = 1}) => json.encode({
      'lesson': n,
      'title': title,
      'patterns': [for (var i = 0; i < patterns; i++) {'id': 'p$i', 'examples': []}],
    });

void main() {
  final orig = GrammarContent.reader;
  tearDown(() => GrammarContent.reader = orig);

  test('서버 판이 있으면 그것, 없으면 앱에 묶은 것 · 빈 스텝은 숨김', () async {
    final bundle = {'grammar/lesson1.json': lesson(1, '묶음 1'), 'grammar/lesson2.json': lesson(2, '묶음 2')};
    final server = {'grammar/lesson1.json': lesson(1, '서버 1'), 'grammar/lesson3.json': lesson(3, '서버 3'), 'grammar/lesson4.json': lesson(4, '빈 것', patterns: 0)};
    GrammarContent.reader = (rel) async => server[rel] ?? bundle[rel];
    final steps = await GrammarContent.load();
    expect(steps.map((s) => s.title), ['서버 1', '묶음 2', '서버 3']);
  });

  test('steps.json 이 없으면 lesson1~15 틀, 있으면 그 순서(앱을 다시 내지 않고 스텝 구성 바꿈)', () async {
    GrammarContent.reader = (rel) async => null;
    expect(await GrammarContent.stepFiles(), [for (var i = 1; i <= 15; i++) 'grammar/lesson$i.json']);
    final files = {
      GrammarContent.stepsFile: json.encode({
        'steps': [
          {'file': 'grammar/lesson2.json'},
          {'file': 'grammar/lesson1.json'},
        ]
      }),
      'grammar/lesson1.json': lesson(1, 'A'),
      'grammar/lesson2.json': lesson(2, 'B'),
    };
    GrammarContent.reader = (rel) async => files[rel];
    expect((await GrammarContent.load()).map((s) => s.title), ['B', 'A']);
  });

  test('서버 목록에서 스텝이 빠지면 안 보임 · 더해지면 보임 · 서버 못 받으면 묶음 목록', () async {
    String steps(List<int> ns) => json.encode({'steps': [for (final n in ns) {'file': 'grammar/lesson$n.json'}]});
    final bundle = {GrammarContent.stepsFile: steps([1, 2, 3]), for (final n in [1, 2, 3]) 'grammar/lesson$n.json': lesson(n, 'S$n')};
    // 서버 못 받음 → 묶음 목록 그대로
    GrammarContent.reader = (rel) async => bundle[rel];
    expect((await GrammarContent.load()).map((s) => s.title), ['S1', 'S2', 'S3']);
    // 서버 목록에서 2 를 빼고 16 을 더함(묶음에는 2 가 있어도 안 보임, 15 를 넘어도 됨)
    final server = {GrammarContent.stepsFile: steps([1, 3, 16]), 'grammar/lesson16.json': lesson(16, 'S16')};
    GrammarContent.reader = (rel) async => server[rel] ?? bundle[rel];
    expect((await GrammarContent.load()).map((s) => s.title), ['S1', 'S3', 'S16']);
  });

  test('언어감각: 내용 없는 레벨·회차는 숨김', () {
    final d = GrammarContent.visibleSense({
      'levels': [
        {'id': 'L1', 'lessons': [{'id': 'a', 'sentences': [{'tl': 'x'}]}, {'id': 'b', 'points': []}]},
        {'id': 'L2', 'lessons': [{'id': 'c', 'sentences': []}]},
        {'id': 'L3', 'lessons': [{'id': 'd', 'points': [{'tip': 't', 'sentences': [{'tl': 'y'}]}]}]},
      ]
    });
    expect([for (final l in d['levels'] as List) l['id']], ['L1', 'L3']);
    expect(((d['levels'] as List).first['lessons'] as List).length, 1);
  });
}
