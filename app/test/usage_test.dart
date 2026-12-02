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
    final cur = json.decode(File('assets/curriculum_pl.json').readAsStringSync()) as Map<String, dynamic>;
    for (final s in (cur['stages'] as List).cast<Map<String, dynamic>>()) {
      for (final id in s['dialogueIds'] as List) {
        expect(tier[id], s['free'] == true ? 'free' : 'pro', reason: '$id');
      }
    }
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
