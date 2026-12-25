import 'dart:convert';

import '../../core/embed_env.dart';
import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/prefs.dart';

import 'app_database.dart';

class SeedLoader {
  /// 번들 `assets/data/version.json` 의 `db`(업데이트 번호)와 저장된 번호가 다르면 DB 를 전부 다시 채운다(사용자 지시 2026-11-04 공통).
  /// 옛 키 `db_seeded_v2` 는 더 쓰지 않는다 — 데이터를 바꾸면 version.json 번호만 올린다.
  static const _kDbVersion = 'db_version';

  final AppDatabase db;
  SeedLoader(this.db);

  Future<void> seedIfNeeded() async {
    final prefs = await Prefs.getInstance();
    final bundled = await bundledVersion();
    await _moveSpeakBest(prefs); // 옛 턴 id 가 살아 있는 동안(다시 채우기 전)에만 옮길 수 있다
    if (prefs.getInt(_kDbVersion) == bundled) return;
    // 한 트랜잭션 — 중간에 앱이 꺼지거나 실패하면 옛 자료와 학습 기록이 그대로 남고 다음에 켤 때 다시 한다.
    await db.transaction(() async {
      await db.delete(db.words).go();
      await _seedWords();
      await _seedVerbs();
      await _seedTurns();
    });
    await prefs.setInt(_kDbVersion, bundled);
  }

  static Future<int> bundledVersion() async {
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/version.json'))) as Map<String, dynamic>;
      return (j['db'] as num).toInt();
    } catch (_) {
      return 0;
    }
  }

  static String? _s(dynamic v) {
    final t = '$v'.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _seedWords() async {
    final String raw;
    try {
      raw = await rootBundle.loadString(assetPath('assets/data/freq/lang_es_top.csv'));
    } catch (_) {
      return;
    }
    final rows = const CsvToListConverter(eol: '\n').convert(raw);
    final batch = <Insertable<WordRow>>[];
    // header: rank,word,pos,gender,ko,freq,cum_pct,region,cefr
    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 9) continue;
      batch.add(WordsCompanion.insert(
        rank: Value(int.tryParse('${row[0]}') ?? 0),
        word: '${row[1]}',
        pos: Value(_s(row[2])),
        gender: Value(_s(row[3])),
        meaningKo: Value(_s(row[4])),
        freq: Value(double.tryParse('${row[5]}')),
        cumPct: Value(double.tryParse('${row[6]}')),
        region: Value(_s(row[7])),
        cefr: Value(_s(row[8])),
      ));
    }
    await db.batch((b) => b.insertAllOnConflictUpdate(db.words, batch));
  }

  Future<void> _seedVerbs() async {
    final Map<String, dynamic> data;
    try {
      final raw = await rootBundle.loadString(assetPath('assets/data/grammar/verbs_core.json'));
      data = json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final verbs = (data['verbs'] as List?) ?? [];
    final batch = <Insertable<VerbRow>>[];
    for (final v in verbs.whereType<Map>()) {
      batch.add(VerbsCompanion.insert(
        infinitive: v['inf'] as String,
        group: v['group'] as String,
        meaningKo: Value(v['ko'] as String?),
        rank: Value(v['rank'] as int?),
        presentJson: Value(v['present'] != null ? json.encode(v['present']) : null),
        preteriteJson: Value(v['preterite'] != null ? json.encode(v['preterite']) : null),
      ));
    }
    await db.batch((b) => b.insertAllOnConflictUpdate(db.verbs, batch));
  }

  /// L1~L3 전체 턴 시딩. 'episodes' 또는 'dialogues' 키 사용.
  Future<void> _seedTurns() async {
    final batch = <Insertable<TurnRow>>[];
    for (final level in ['L1', 'L2', 'L3']) {
      final Map<String, dynamic> data;
      try {
        final raw = await rootBundle.loadString(assetPath('assets/data/dialogues/$level.json'));
        data = json.decode(raw) as Map<String, dynamic>;
      } catch (_) {
        continue;
      }
      final variety = (data['variety'] as String?) ?? 'es_ES';
      final units = (data['episodes'] as List?) ?? (data['dialogues'] as List?) ?? [];
      for (final ep in units) {
        final epMap = ep as Map<String, dynamic>;
        final epId = epMap['id'] as String?;
        final turns = (epMap['turns'] as List?) ?? [];
        for (final t in turns) {
          final m = t as Map<String, dynamic>;
          batch.add(TurnsCompanion.insert(
            level: level,
            variety: Value(variety),
            episodeId: Value(epId),
            num: m['num'] as int,
            speaker: m['speaker'] as String,
            es: m['es'] as String,
            rd: Value(m['rd'] as String?),
            ko: Value(m['ko'] as String?),
            note: Value(m['note'] as String?),
            tagsJson: Value(m['tags'] != null ? json.encode(m['tags']) : null),
          ));
        }
      }
    }
    if (batch.isNotEmpty) {
      // 재시딩: turnId 가 새로 발급되므로 학습 기록은 (레벨·편·턴 번호)로 기억했다가 새 turnId 에 되붙인다(2026-12-26).
      final saved = await _snapshotProgress();
      await db.delete(db.userProgress).go();
      await db.delete(db.turns).go();
      await db.batch((b) => b.insertAll(db.turns, batch));
      await _restoreProgress(saved);
    }
  }

  /// 자료를 다시 채워도 바뀌지 않는 턴 이름.
  static String turnKey(TurnRow t) => '${t.level}/${t.episodeId}/${t.num}';

  /// 말하기 연습에서 통과한 가장 높은 단계(Prefs 키).
  static String speakBestKey(TurnRow t) => 'speak_best_${turnKey(t)}';

  /// 옛 말하기 기록 `speak_best_<턴 id>` → [speakBestKey]. 옮긴 옛 키는 지우므로 여러 번 불러도 된다.
  Future<void> _moveSpeakBest(Prefs prefs) async {
    final old = {
      for (final k in prefs.getKeys())
        if (k.startsWith('speak_best_')) ?int.tryParse(k.substring('speak_best_'.length)): k,
    };
    if (old.isEmpty) return;
    final byId = {for (final t in await db.select(db.turns).get()) t.id: t};
    for (final MapEntry(key: id, value: k) in old.entries) {
      final t = byId[id], v = prefs.getInt(k) ?? 0;
      if (t != null && v > (prefs.getInt(speakBestKey(t)) ?? 0)) await prefs.setInt(speakBestKey(t), v);
      await prefs.remove(k); // 없는 턴의 기록은 버린다
    }
  }

  Future<Map<String, UserProgressRow>> _snapshotProgress() async {
    final byId = {for (final t in await db.select(db.turns).get()) t.id: t};
    return {
      for (final p in await db.select(db.userProgress).get())
        if (byId[p.turnId] case final t?) turnKey(t): p,
    };
  }

  Future<void> _restoreProgress(Map<String, UserProgressRow> saved) async {
    if (saved.isEmpty) return;
    final rows = [
      for (final t in await db.select(db.turns).get())
        if (saved[turnKey(t)] case final p?) p.copyWith(turnId: t.id), // 없어진 턴의 기록은 버린다
    ];
    await db.batch((b) => b.insertAll(db.userProgress, rows));
  }

  Future<int> turnCount() => db.turns.count().getSingle();
  Future<int> verbCount() => db.verbs.count().getSingle();
  Future<int> wordCount() => db.words.count().getSingle();
}
