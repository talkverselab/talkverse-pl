import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 회화 폴더를 새로 만들고 pubspec 에 적지 않으면 그 편이 앱에 실리지 않는다(2026-12-29 R2/study 한 편이 빠져 있었음).
void main() {
  test('회화 폴더는 모두 pubspec assets 에 있다', () {
    final spec = File('pubspec.yaml').readAsStringSync();
    final dirs = {
      for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.json') && !spec.contains('- ${f.path}')) '${f.parent.path}/'
    };
    expect([for (final d in dirs) if (!RegExp('- ${RegExp.escape(d)}\\s*\$', multiLine: true).hasMatch(spec)) d], isEmpty);
  });
}
