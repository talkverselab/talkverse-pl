import 'dart:convert';

import 'script_sync.dart';

/// 문법 파트 내용 받기(사용자 지시 2026-11-23 「스텝 10 까지 다 미리 만들어놓고 DB업데이트 하면서 업뎃되게」, uk 전달).
///
/// 틀만 코드, 내용은 데이터: 스텝 목록·순서는 `grammar/steps.json`, 스텝마다 내용은 그 파일이 가리키는 `grammar/lessonN.json`.
/// 둘 다 서버 원고([ScriptSync], 회화와 같은 길)에 새 판이 있으면 그것, 없으면 앱에 묶은 것. 내용 없는 스텝(파일 없음·패턴 0)은 숨긴다 —
/// 서버에 내용이 올라오면 다음 실행에서 저절로 나타난다. steps.json 이 없으면 lesson1~15 를 차례로 본다.
class GrammarStep {
  final int number;
  final String title;
  final String subtitle;
  final List<Map<String, dynamic>> stages;
  final List<Map<String, dynamic>> patterns;
  const GrammarStep(this.number, this.title, this.subtitle, this.stages, this.patterns);
}

class GrammarContent {
  static const stepsFile = 'grammar/steps.json';
  static const defaultSteps = 15; // 사용자 「스텝 15까지 하자 내용이 없으면 자동으로 안나타나게」(11-23)

  /// 원고 한 파일 읽기(없으면 null). 기본 = 서버 판 → 앱 안 것. 시험에서 바꿔 끼운다.
  static Future<String?> Function(String rel) reader = _read;

  static Future<String?> _read(String rel) async {
    final sync = ScriptSync.instance;
    await sync.init();
    if (sync.removed.contains(rel)) return null; // 서버에서 뺀 파일
    try {
      return await sync.load(rel);
    } catch (_) {
      return null; // 앱에도 서버에도 없음
    }
  }

  /// 스텝 파일 목록(순서대로).
  static Future<List<String>> stepFiles() async {
    final raw = await reader(stepsFile);
    if (raw != null) {
      try {
        final d = json.decode(raw) as Map<String, dynamic>;
        final files = [for (final s in (d['steps'] as List? ?? const [])) if (s is Map && s['file'] is String) '${s['file']}'];
        if (files.isNotEmpty) return files;
      } catch (_) {}
    }
    return [for (var i = 1; i <= defaultSteps; i++) 'grammar/lesson$i.json'];
  }

  /// 내용 있는 스텝만.
  static Future<List<GrammarStep>> load() async {
    final out = <GrammarStep>[];
    final files = await stepFiles();
    for (final (k, rel) in files.indexed) {
      final raw = await reader(rel);
      if (raw == null) continue;
      try {
        final d = json.decode(raw) as Map<String, dynamic>;
        final patterns = [for (final p in (d['patterns'] as List? ?? const [])) Map<String, dynamic>.from(p as Map)];
        if (patterns.isEmpty) continue;
        out.add(GrammarStep(
          (d['lesson'] as num?)?.toInt() ?? k + 1,
          d['title'] as String? ?? '',
          d['subtitle'] as String? ?? '',
          [for (final s in (d['stages'] as List? ?? const [])) Map<String, dynamic>.from(s as Map)],
          patterns,
        ));
      } catch (_) {}
    }
    return out;
  }

  /// 언어감각 과정: 내용 없는 레벨(회차마다 문장·요점·다른 메뉴 버튼이 하나도 없음)은 숨긴다.
  static Map<String, dynamic> visibleSense(Map<String, dynamic> d) {
    bool filled(Map ls) =>
        ls['open'] != null || ((ls['sentences'] as List?)?.isNotEmpty ?? false) || ((ls['points'] as List?)?.any((p) => ((p as Map)['sentences'] as List?)?.isNotEmpty ?? (p['tip'] != null)) ?? false);
    final levels = [
      for (final lv in (d['levels'] as List? ?? const []).cast<Map<String, dynamic>>())
        if ((lv['lessons'] as List? ?? const []).any((ls) => filled(ls as Map)))
          {...lv, 'lessons': [for (final ls in (lv['lessons'] as List).cast<Map<String, dynamic>>()) if (filled(ls)) ls]},
    ];
    return {...d, 'levels': levels};
  }
}
