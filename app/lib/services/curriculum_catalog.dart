import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/embed_env.dart';
import '../core/prefs.dart';

/// 토크버스 커리큘럼 단계 목록(CURRICULUM_SPEC §12, 사용자 지시 11-23 「토크버스 커리큘럼에 들어갈 내용도 모두 DB에서」·「5단계 까지」).
///
/// 앱에 묶은 `assets/curriculum_pl.json` 이 바탕이고, 서버 `GET https://talkverse.uk/api/curriculum/pl` 의 rev 가 더 크면 받아 기기에 두고 그것을 쓴다
/// (다음에 커리큘럼을 열 때부터). 단계마다 편 목록은 서버가 정하고, 앱에 없는 편 id 는 건너뛰며, 편이 0개인 단계는 숨긴다.
/// JSON 이 없거나 깨지면 [stages] 가 비고 — 커리큘럼은 옛 동작(회화 레벨 R 기준)으로 돈다.
class CurriculumStage {
  final int n;
  final String title;
  final String desc;
  final List<String> dialogueIds;
  final List<int> pick; // 고를 개수(없으면 3·5·10)
  final int pass; // 통과 점수(없으면 80)
  final Map<String, int> daily; // 하루 새 편 light·normal·focus(없으면 1·2·3)
  const CurriculumStage(this.n, this.title, this.desc, this.dialogueIds,
      {this.pick = const [3, 5, 10], this.pass = 80, this.daily = const {'light': 1, 'normal': 2, 'focus': 3}});

  CurriculumStage withIds(List<String> ids) => CurriculumStage(n, title, desc, ids, pick: pick, pass: pass, daily: daily);
}

class CurriculumCatalog {
  CurriculumCatalog._();
  static final CurriculumCatalog instance = CurriculumCatalog._();

  static const asset = 'assets/curriculum_pl.json';
  static const url = 'https://talkverse.uk/api/curriculum/pl';
  static const _kStore = 'curriculum_catalog';

  int rev = 0;
  List<CurriculumStage> stages = const [];
  bool _loaded = false;

  /// 시험용 — 서버 요청을 바꿔 끼운다(null = 못 받음).
  @visibleForTesting
  Future<String?> Function(String url)? fetch;

  /// 옛 진도의 R 레벨 → 단계(기본 대응 R0·R1 → 1, R2 → 2 … R5 → 5).
  static String stageOfLegacy(String r) {
    final m = RegExp(r'^R(\d)$').firstMatch(r);
    if (m == null) return r;
    final n = int.parse(m[1]!);
    return '${n <= 1 ? 1 : n}';
  }

  /// JSON 한 벌을 읽어 단계로(형식이 틀리면 null).
  static (int, List<CurriculumStage>)? parse(String raw) {
    try {
      final d = json.decode(raw) as Map<String, dynamic>;
      final out = <CurriculumStage>[];
      for (final s in (d['stages'] as List? ?? const [])) {
        if (s is! Map) continue;
        final n = (s['n'] as num?)?.toInt();
        if (n == null) continue;
        final pick = [for (final x in (s['pick'] as List? ?? const [])) if (x is num && x > 0) x.toInt()];
        final dl = s['daily'] is Map ? (s['daily'] as Map) : const {};
        final daily = {
          for (final (k, v) in const [('light', 1), ('normal', 2), ('focus', 3)]) k: (dl[k] is num && (dl[k] as num) > 0) ? (dl[k] as num).toInt() : v,
        };
        final pass = s['pass'] is num && (s['pass'] as num) > 0 && (s['pass'] as num) <= 100 ? (s['pass'] as num).toInt() : 80;
        out.add(CurriculumStage(n, '${s['title'] ?? '$n단계'}', '${s['desc'] ?? ''}', [for (final i in (s['dialogueIds'] as List? ?? const [])) '$i'],
            pick: pick.isEmpty ? const [3, 5, 10] : pick, pass: pass, daily: daily));
      }
      out.sort((a, b) => a.n.compareTo(b.n));
      return ((d['rev'] as num?)?.toInt() ?? 0, out);
    } catch (_) {
      return null;
    }
  }

  /// 묶음 → 기기에 받아 둔 서버 판(rev 가 더 크면). 서버 확인은 뒤에서.
  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final b = parse(utf8.decode((await rootBundle.load(assetPath(asset))).buffer.asUint8List()));
      if (b != null) {
        rev = b.$1;
        stages = b.$2;
      }
    } catch (_) {}
    try {
      final saved = (await Prefs.getInstance()).getString(_kStore);
      final s = saved == null ? null : parse(saved);
      if (s != null && s.$1 > rev && s.$2.isNotEmpty) {
        rev = s.$1;
        stages = s.$2;
      }
    } catch (_) {}
    refresh();
  }

  /// 서버 rev 가 더 크면 받아 두고 바로 바꿔 쓴다. 바뀌었으면 true.
  Future<bool> refresh() async {
    try {
      final raw = await (fetch ?? _get)(url);
      final s = raw == null ? null : parse(raw);
      if (s == null || s.$1 <= rev || s.$2.isEmpty) return false;
      await (await Prefs.getInstance()).setString(_kStore, raw!);
      rev = s.$1;
      stages = s.$2;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// 편이 하나라도 앱에 있는 단계만(앱에 없는 id 는 [known] 으로 거른다).
  List<CurriculumStage> visible(bool Function(String id) known) => [
        for (final s in stages)
          if (s.dialogueIds.any(known)) s.withIds(s.dialogueIds.where(known).toList()),
      ];

  @visibleForTesting
  void reset() {
    _loaded = false;
    rev = 0;
    stages = const [];
  }

  static Future<String?> _get(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-pl/0.1');
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      return await res.transform(utf8.decoder).join();
    } finally {
      client.close(force: true);
    }
  }
}
