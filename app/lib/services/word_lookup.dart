import 'package:drift/drift.dart';

import '../data/db/app_database.dart';
import '../embed.dart';

/// 기본형(레마) → 단어장(빈도 단어 표) 항목 — 문장 레마 칩·낱말 해부용(사용자 지시 2026-11-04). 없으면 빠진다.
class WordLookup {
  WordLookup._();
  static final Map<String, WordRow?> _cache = {};

  static Future<Map<String, WordRow>> byLemmas(Iterable<String> bases) async {
    final keys = bases.map((b) => b.toLowerCase()).where((b) => b.isNotEmpty).toSet();
    final ask = keys.where((k) => !_cache.containsKey(k)).toList();
    if (ask.isNotEmpty) {
      final rows = await (appDb.select(appDb.words)..where((w) => w.word.lower().isIn(ask))).get();
      for (final k in ask) {
        final hit = rows.where((r) => r.word.toLowerCase() == k).toList()..sort((a, b) => a.rank.compareTo(b.rank));
        _cache[k] = hit.isEmpty ? null : hit.first;
      }
    }
    return {for (final k in keys) if (_cache[k] != null) k: _cache[k]!};
  }
}
