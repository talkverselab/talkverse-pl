import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/services/usage.dart';

void main() {
  test('화면 목록 — ID 꼴·겹침 없음·무료/유료 경계가 앱 잠금과 같음', () {
    final j = json.decode(File('tool/usage_catalog.json').readAsStringSync()) as Map<String, dynamic>;
    final pages = (j['pages'] as List).cast<Map<String, dynamic>>();
    final tier = {for (final p in pages) p['page'] as String: p['tier'] as String};
    expect(tier.length, pages.length);
    expect(tier.keys.every(RegExp(r'^[\w./:#-]{1,120}$').hasMatch), isTrue);
    // 회화 편의 경계 = 편 파일의 free 표시(12-03: L0 전부 · L1 절반 · L2~L4 다섯 편씩)
    var free = 0;
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R[0-4]/.+\.json$').hasMatch(f.path))) {
      final d = json.decode(f.readAsStringSync()) as Map<String, dynamic>;
      expect(tier[d['id']], d['free'] == true ? 'free' : 'pro', reason: '${d['id']}');
      if (d['free'] == true) free++;
    }
    expect(free, 76); // 66 + 토크버스 필수 회화 10편(12-19 다섯 · 12-25 다섯)
    expect(tier['sense/L5-talk'], 'free');
    expect(tier['sense/L6-talk'], 'pro');
    expect(tier['grammar/step1'], 'free');
    expect(tier['l0/day1'], 'free');
    expect(tier['l0/day11'], 'free');
  });

  test('열람률 — free 는 세지 않고, 환불 기준은 서버 rule.none_from', () {
    final j = {
      'tiers': [
        {'tier': 'free', 'total': 50, 'viewed': 40},
        {'tier': 'pro', 'total': 80, 'viewed': 8},
      ],
      'rule': {'none_from': 0.4},
    };
    expect(Usage.parse(j), (viewed: 8, total: 80, cut: 40));
    expect(Usage.parse({...j, 'rule': null})!.cut, Usage.refundCutPct);
    expect(Usage.parse({'tiers': []}), isNull);
  });
}
