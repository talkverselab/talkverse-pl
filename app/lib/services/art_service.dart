import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import '../core/prefs.dart';

import 'content_sync.dart';
import 'learner_prefs.dart';

/// 단어 그림(talkverse.uk 공용 그림 저장소) — 2026-11-03.
///
/// talkverse.uk 세션이 Cloudflare 에 올린 공개 API(인증 없음) — 일본어앱에서 옮김(2026-11-02). 폴란드어 세트는 아직 0장:
/// - 목록 `GET https://auth.talkverse.uk/art/pl/manifest?level=R1` (level 생략 = 전체)
///   → `{lang, level, count, base, items:[{id, rank, level, word, reading, ko, en, pos, key_1024, key_512}]}`
/// - 그림 = `base + key` (512·1024 webp, 1년 캐시). 
/// 매니페스트는 Prefs 에 하루 캐시하고, 없으면 그림 없이 카드가 그대로 나온다(실패해도 화면은 멀쩡해야 한다).
class ArtService {
  ArtService._();
  static final ArtService instance = ArtService._();

  static const manifestUrl = 'https://auth.talkverse.uk/art/pl/manifest';
  static const _prefKey = 'art_manifest_pl_v1';
  static const _prefAt = 'art_manifest_pl_at';
  static const _ttl = Duration(hours: 24);

  String _base = '';
  final Map<String, String> _byWord = {}; // word → key_512
  Future<void>? _loading;
  bool get isLoaded => _byWord.isNotEmpty;

  /// 낱말이 정확히 맞을 때만 512px 그림 주소, 없으면 null. 순위로는 찾지 않는다 — 그림 목록과 앱 낱말표의 순위가 달라 남의 그림이 붙는다(사용자 지시 2026-12-26).
  Future<String?> urlFor(String word) async {
    await _ensure();
    final key = _byWord[word];
    if (key == null || _base.isEmpty) return null;
    return _base.endsWith('/') ? '$_base$key' : '$_base/$key';
  }

  /// 문장 안에 들어 있는 그림 단어 중 가장 긴 것의 그림. 핵심 단어에 그림이 없을 때의 보조.
  Future<MapEntry<String, String>?> urlInText(String text) async {
    await _ensure();
    if (_base.isEmpty || text.isEmpty) return null;
    String? best;
    final words = text.toLowerCase().split(RegExp(r"[^\p{L}\p{N}'-]+", unicode: true)).toSet(); // 라틴 문자(ą·ł·ż 포함) — 낱말 단위로(부분 문자열 오인 방지)
    for (final w in _byWord.keys) {
      if (w.length < 2 || !words.contains(w.toLowerCase())) continue;
      if (best == null || w.length > best.length) best = w;
    }
    if (best == null) return null;
    final key = _byWord[best]!;
    return MapEntry(best, _base.endsWith('/') ? '$_base$key' : '$_base/$key');
  }

  /// 줄(1부터)·전체 줄 수·컷 수 → 컷 번호. 대사를 컷 수로 고르게 나눈다(모든 앱 공통 규칙 2026-12-26): floor((줄-1)×컷/전체)+1.
  /// 12줄·4컷 = 3·3·3·3. 컷이 줄 수의 반이면 옛 「두 줄에 한 컷」과 같다.
  static int cutNo(int turnNum, int total, int cuts) => total <= 0 || cuts <= 0 ? 1 : ((turnNum - 1) * cuts ~/ total + 1).clamp(1, cuts);

  /// 편의 장면 컷 URL(턴 번호 1부터, [total] = 그 편의 전체 줄 수). 컷 수 = 그 편(여자판은 여자판)의 가장 큰 컷 번호, 빠진 컷은 가장 가까운 컷. 시작 때 받은 장면 매니페스트 색인(ContentSync)에서 찾는다 — 없으면 null.
  /// 학습자가 여자면 `<편id>_f` 컷을 먼저(없으면 기본 컷) — 일본어앱과 같음(2026-11-04 공통).
  String? sceneCut(String episodeId, int turnNum, {required int total}) {
    final sync = ContentSync.instance;
    String? at(Map<int, String>? cuts) {
      if (cuts == null || cuts.isEmpty) return null;
      final n = cutNo(turnNum, total, cuts.keys.reduce((a, b) => a > b ? a : b));
      final k = cuts[n] ?? cuts[cuts.keys.reduce((a, b) => (a - n).abs() <= (b - n).abs() ? a : b)];
      return k == null ? null : '${sync.base}/$k';
    }
    if (LearnerPrefs.isFemale) {
      final f = at(sync.sceneIndex['${episodeId}_f']);
      if (f != null) return f;
    }
    return at(sync.sceneIndex[episodeId]);
  }

  /// 로드 없이 즉시 조회(이미 받아 둔 경우만).
  String? urlForSync(String word) {
    final key = _byWord[word];
    if (key == null || _base.isEmpty) return null;
    return _base.endsWith('/') ? '$_base$key' : '$_base/$key';
  }

  Future<void> _ensure() => _loading ??= _load();

  Future<void> _load() async {
    final prefs = await Prefs.getInstance();
    final at = prefs.getInt(_prefAt) ?? 0;
    final cached = prefs.getString(_prefKey);
    final fresh = DateTime.now().millisecondsSinceEpoch - at < _ttl.inMilliseconds;
    if (cached != null && fresh && _apply(cached)) return;
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse(manifestUrl));
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        if (_apply(body)) {
          await prefs.setString(_prefKey, body);
          await prefs.setInt(_prefAt, DateTime.now().millisecondsSinceEpoch);
          client.close();
          return;
        }
      }
      client.close();
    } catch (e) {
      debugPrint('ArtService: manifest 실패 $e');
    }
    if (cached != null) _apply(cached); // 오래된 캐시라도 쓴다
  }

  bool _apply(String body) {
    try {
      final j = json.decode(body) as Map<String, dynamic>;
      final base = j['base'] as String? ?? '';
      final items = j['items'] as List<dynamic>? ?? const [];
      if (base.isEmpty || items.isEmpty) return false;
      _base = base;
      _byWord.clear();
      for (final it in items) {
        final m = it as Map<String, dynamic>;
        final key = m['key_512'] as String? ?? m['key_1024'] as String?;
        if (key == null) continue;
        final w = m['word'] as String?;
        if (w != null && w.isNotEmpty) _byWord[w] = key;
      }
      // 낱말표에서 이름을 바로잡은 낱말(dala → z dala, 12-26) — 서버 그림은 옛 이름으로 있다.
      if (_byWord['dala'] case final k?) _byWord.putIfAbsent('z dala', () => k);
      return _byWord.isNotEmpty;
    } catch (e) {
      debugPrint('ArtService: manifest 파싱 실패 $e');
      return false;
    }
  }
}
