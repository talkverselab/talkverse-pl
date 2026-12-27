import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/achievements.dart';
import '../services/ko_reading.dart';
import '../services/learner_prefs.dart';
import '../services/script_sync.dart';
import '../services/tts_service.dart';
import '../services/usage.dart';
import '../widgets/l0_map.dart';

/// L0 「자주 쓰는 문장」 — 폴란드 사람이 정말 많이 쓰는 문장, 하루 20문장(사용자 12-02, 베트남어앱 과정이 본보기).
/// 2일차부터 맨 위에 누적 복습(전날까지 배운 문장 전부). 복습 = 한국어 뜻을 보고 말해 본 뒤 답을 열고 **아는 문장만 체크**.
/// 달성률 = 복습한 문장 가운데 체크한 비율. 낮아도 그대로 보여 주고, 꾸짖는 말 없이 칭찬만 한다.
/// 자료 `assets/data/sentences/pl_l0_sentences.json`(pl = 남성 화자판, pl_f = 여성 화자판 — 다를 때만).
class L0Item {
  final String id, pl, rd, ko;
  const L0Item(this.id, this.pl, this.rd, this.ko);
}

class L0Data {
  static const perDay = 20;
  static List<L0Item>? _cache;
  static bool? _cacheFemale;
  static int _cacheRev = -1; // 서버 원고 판이 바뀌면 다시 읽는다

  /// 묶음 JSON → 문장 목록. [female] 이면 여성 화자판이 있는 문장은 그 판으로.
  static List<L0Item> parse(String raw, {bool female = false}) => [
        for (final s in ((json.decode(raw) as Map<String, dynamic>)['sentences'] as List).cast<Map<String, dynamic>>())
          L0Item(
            s['id'] as String,
            (female ? s['pl_f'] as String? : null) ?? s['pl'] as String,
            (female ? s['rd_f'] as String? : null) ?? (s['rd'] as String? ?? ''),
            s['ko'] as String? ?? '',
          ),
      ];

  /// 상황 묶음(uk 12-13 「L0 상황 지도」 — 한국어앱 본보기). n번째 묶음 = bundles[n-1]. 묶음 표가 없으면 비어 있고 20문장씩 「n일차」.
  static List<L0Bundle> bundles = const [];
  static List<int> _sizes = const [];

  static Future<List<L0Item>> load() async {
    final female = LearnerPrefs.isFemale;
    await ScriptSync.instance.init();
    final rev = ScriptSync.instance.shownRev;
    if (_cache == null || _cacheFemale != female || _cacheRev != rev) {
      final file = parse(await ScriptSync.instance.load('sentences/pl_l0_sentences.json'), female: female);
      var table = const <L0Bundle>[];
      try {
        table = parseBundles(await ScriptSync.instance.load('sentences/pl_l0_bundles.json'));
      } catch (_) {}
      _cache = arrange(file, table);
      if (bundles.isNotEmpty) {
        try {
          await L0Progress.migrate(file, bundles);
          await L0Progress.migrateIds(bundles);
        } catch (_) {}
      }
      _cacheFemale = female;
      _cacheRev = rev;
    }
    return _cache!;
  }

  static List<L0Bundle> parseBundles(String raw) => [
        for (final s in ((json.decode(raw) as Map<String, dynamic>)['sets'] as List).cast<Map<String, dynamic>>())
          L0Bundle(s['id'] as String, s['title'] as String? ?? '', s['place'] as String? ?? '', (s['ids'] as List).cast<String>()),
      ];

  /// 문장을 묶음 차례로 다시 늘어놓는다. 표에 없는 문장은 맨 뒤 묶음에 붙인다. 표가 없으면 파일 차례 그대로(20문장씩).
  static List<L0Item> arrange(List<L0Item> all, List<L0Bundle> table) {
    final by = {for (final x in all) x.id: x};
    final out = <L0Item>[], sizes = <int>[], kept = <L0Bundle>[];
    for (final t in table) {
      final part = [for (final id in t.ids) ?by.remove(id)];
      if (part.isEmpty) continue;
      out.addAll(part);
      sizes.add(part.length);
      kept.add(L0Bundle(t.id, t.title, t.place, [for (final x in part) x.id]));
    }
    if (kept.isEmpty) {
      bundles = const [];
      _sizes = const [];
      return all;
    }
    if (by.isNotEmpty) {
      final last = kept.removeLast();
      kept.add(L0Bundle(last.id, last.title, last.place, [...last.ids, ...by.keys]));
      out.addAll(by.values);
      sizes[sizes.length - 1] += by.length;
    }
    bundles = kept;
    _sizes = sizes;
    return out;
  }

  static bool get _bundled => _sizes.isNotEmpty;
  static int _start(int day) => _bundled ? _sizes.take(day - 1).fold<int>(0, (a, b) => a + b) : (day - 1) * perDay;
  static int _size(int day) => _bundled ? (day >= 1 && day <= _sizes.length ? _sizes[day - 1] : 0) : perDay;

  static int days(int total) => _bundled ? _sizes.length : (total + perDay - 1) ~/ perDay;
  static List<L0Item> ofDay(List<L0Item> all, int day) => all.skip(_start(day)).take(_size(day)).toList();
  static List<L0Item> before(List<L0Item> all, int day) => all.take(_start(day)).toList();
  static L0Bundle? bundleOf(int day) => day >= 1 && day <= bundles.length ? bundles[day - 1] : null;

  /// 묶음 이름(상황, 화면 언어로). 표가 없으면 「n일차」.
  static String titleOf(int day) {
    final t = bundleOf(day)?.title ?? '';
    return t.isEmpty ? trf('{0}일차', [day]) : tr(t);
  }
}

/// 상황 묶음 하나 — 장소(place = map_places.json 의 id)에 걸린다.
class L0Bundle {
  final String id, title, place;
  final List<String> ids;
  const L0Bundle(this.id, this.title, this.place, this.ids);
}

/// 기록 — 말할 수 있다고 체크한 문장, 새 문장을 본 날, 가장 높았던 달성률.
class L0Progress {
  // 본 묶음: v2 = 묶음 차례(12-13 상황 묶음), 옛 v1 = 20문장씩 일차 — [migrate] 가 한 번 옮긴다.
  static const _kKnown = 'l0_known_v1', _kDays = 'l0_days_v2', _kSeen = 'l0_seen_bundles_v1', _kOldDays = 'l0_days_v1', _kMigrated = 'l0_bundles_migrated_v1', _kBest = 'l0_best_v1', _kRuns = 'l0_runs_v1';

  /// 옛 일차 기록 → 묶음 기록(한 번만). [fileOrder] = 문장 파일 차례(옛 N일차 = 20개씩 N번째). 묶음의 문장이 모두 옛날에 본 일차 안이면 「본 묶음」.
  static Future<void> migrate(List<L0Item> fileOrder, List<L0Bundle> table, {int oldPerDay = 20}) async {
    final p = await Prefs.getInstance();
    if (p.getBool(_kMigrated) ?? false) return;
    final oldDays = (p.getStringList(_kOldDays) ?? const []).map(int.tryParse).whereType<int>().toSet();
    if (oldDays.isNotEmpty) {
      final idx = {for (final (i, x) in fileOrder.indexed) x.id: i};
      bool seenAt(String id) => idx[id] != null && oldDays.contains(idx[id]! ~/ oldPerDay + 1);
      final seen = (p.getStringList(_kDays) ?? <String>[]).toSet();
      for (final (i, b) in table.indexed) {
        if (b.ids.isNotEmpty && b.ids.every(seenAt)) seen.add('${i + 1}');
      }
      await p.setStringList(_kDays, seen.toList());
    }
    await p.setBool(_kMigrated, true);
  }

  static Future<Set<String>> known() async => ((await Prefs.getInstance()).getStringList(_kKnown) ?? const []).toSet();

  /// 본 묶음을 차례(v2) 대신 묶음 id 로 — 서버에서 묶음이 끼워지거나 순서가 바뀌어도 다른 묶음에 붙지 않게(한 번만, 2026-12-26).
  static Future<void> migrateIds(List<L0Bundle> table) async {
    final p = await Prefs.getInstance();
    if (p.containsKey(_kSeen)) return;
    final old = (p.getStringList(_kDays) ?? const []).map(int.tryParse).toSet();
    await p.setStringList(_kSeen, [for (final (i, b) in table.indexed) if (old.contains(i + 1)) b.id]);
  }

  static Future<Set<int>> seenDays() async {
    final p = await Prefs.getInstance();
    if (L0Data.bundles.isEmpty) return (p.getStringList(_kDays) ?? const []).map(int.parse).toSet();
    final seen = (p.getStringList(_kSeen) ?? const []).toSet();
    return {for (final (i, b) in L0Data.bundles.indexed) if (seen.contains(b.id)) i + 1};
  }

  static Future<void> markDay(int day) async {
    final p = await Prefs.getInstance();
    final id = L0Data.bundleOf(day)?.id;
    final key = id == null ? _kDays : _kSeen;
    await p.setStringList(key, {...?p.getStringList(key), id ?? '$day'}.toList());
    Achieve.touch(); // 공부한 날(달성률)
  }

  /// 복습 한 번을 적고 칭찬 줄을 돌려준다. [reviewed] 가운데 [checked] 만 「말할 수 있는 문장」으로 남긴다.
  static Future<List<String>> record(Set<String> reviewed, Set<String> checked) async {
    final p = await Prefs.getInstance();
    final k = (p.getStringList(_kKnown) ?? <String>[]).toSet()
      ..removeAll(reviewed)
      ..addAll(checked);
    await p.setStringList(_kKnown, k.toList());
    final pct = reviewed.isEmpty ? 0 : (checked.length * 100 / reviewed.length).floor();
    final best = p.getInt(_kBest) ?? 0, runs = p.getInt(_kRuns) ?? 0;
    await p.setInt(_kRuns, runs + 1);
    if (pct > best) await p.setInt(_kBest, pct);
    Achieve.touch();
    return cheer(pct, best, runs);
  }

  /// 칭찬만 한다 — 얼마 만에 오든, 몇 %든.
  static List<String> cheer(int pct, int best, int runs) {
    final step = pct ~/ 10 * 10;
    return [
      if (runs == 0) tr('🌱 첫 복습을 해냈어요. 시작이 제일 어려운 거예요!') else tr('👏 오늘도 복습했어요. 꾸준함이 실력이에요.'),
      if (step > best ~/ 10 * 10)
        if (step >= 100)
          tr('🏆 달성률 100%! 전부 말했어요. 정말 대단해요!')
        else if (step >= 80)
          trf('🎉 달성률 {0}% 달성! 목표였던 80%를 넘었어요!', [step])
        else if (step >= 50)
          trf('🎉 달성률 {0}% 달성! 절반을 넘었어요. 입에 붙기 시작했어요.', [step])
        else
          trf('👏 달성률 {0}% 달성! 지난번보다 더 많이 말했어요.', [step]),
      if (pct < 50) tr('달성률이 낮아도 괜찮아요. 5일만 누적 복습하면 50%를 넘어요.'),
    ];
  }
}

/// 읽어 주기 — 음성을 못 쓰는 기기에서도 화면은 멈추지 않는다.
void _say(String text) => TtsService.instance.speak(text).catchError((_) {});

Widget _meter(int pct) => Row(children: [
      Text(tr('달성률'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.sumiLight)),
      const SizedBox(width: 10),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: pct / 100, minHeight: 8, color: AppColors.matcha, backgroundColor: AppColors.line),
        ),
      ),
      const SizedBox(width: 10),
      Text('$pct%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.sumi)),
    ]);

/// 첫 화면 — 동네 지도 + 상황 묶음 목록(묶음 표가 없으면 날짜 목록).
class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<L0Item>? _all;
  Set<int> _seen = {};
  Set<String> _known = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final seen = await L0Progress.seenDays(), known = await L0Progress.known();
    if (mounted) {
      setState(() {
        _all = all;
        _seen = seen;
        _known = known;
      });
    }
  }

  Future<void> _open(int day) async {
    await openPane(context, (_) => L0DayScreen(day: day));
    _load();
  }

  /// 동네 지도 — 장소 핀 = 그곳의 상황 묶음들. 핀 위 숫자 = 본 묶음 / 묶음 수.
  Widget _map() => FutureBuilder<List<L0Place>>(
        future: L0Place.load(),
        builder: (context, snap) {
          final at = <String, List<int>>{};
          for (var n = 1; n <= L0Data.bundles.length; n++) {
            (at[L0Data.bundles[n - 1].place] ??= []).add(n);
          }
          final places = [for (final p in snap.data ?? const <L0Place>[]) if (at.containsKey(p.id)) p];
          return L0PlaceMap(
            key: const ValueKey('l0-map'),
            places: places,
            total: {for (final p in places) p.id: at[p.id]!.length},
            done: {for (final p in places) p.id: at[p.id]!.where(_seen.contains).length},
            onTap: (p) => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              backgroundColor: AppColors.washi,
              builder: (sheet) => SafeArea(
                child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
                  Row(children: [
                    Text(p.emoji, style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: 8),
                    Text(tr(p.name), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.sumi)),
                  ]),
                  const SizedBox(height: 8),
                  for (final n in at[p.id]!)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(L0Data.titleOf(n), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.sumi)),
                      subtitle: Text(trf('새 문장 {0}개', [L0Data.ofDay(_all!, n).length]), style: const TextStyle(fontSize: 12)),
                      trailing: _seen.contains(n) ? const Icon(Icons.check_circle, color: AppColors.matcha) : const Icon(Icons.chevron_right, color: AppColors.muted),
                      onTap: () {
                        Navigator.pop(sheet);
                        _open(n);
                      },
                    ),
                ]),
              ),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('L0 자주 쓰는 문장')), actions: const [KoReadingToggleAction()]),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
              children: [
                Text(
                  L0Data.bundles.isEmpty
                      ? tr('폴란드 사람이 정말 많이 쓰는 문장이에요. 하루 20문장, 2일차부터는 누적 복습이 맨 위에 옵니다. 처음엔 달성률이 10%여도 괜찮아요.')
                      : tr('폴란드 사람이 정말 많이 쓰는 문장을 상황별로 묶었어요. 두 번째 묶음부터는 누적 복습이 맨 위에 옵니다. 처음엔 달성률이 10%여도 괜찮아요.'),
                  style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5),
                ),
                const SizedBox(height: 12),
                _meter(() {
                  final learned = _seen.fold<int>(0, (n, d) => n + L0Data.ofDay(all, d).length);
                  return learned == 0 ? 0 : (_known.length * 100 / learned).floor().clamp(0, 100);
                }()),
                if (L0Data.bundles.any((b) => b.place.isNotEmpty)) ...[
                  const SizedBox(height: 14),
                  _map(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                    child: Text(tr('장소를 누르면 그곳의 상황이 펼쳐져요'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ),
                ],
                const SizedBox(height: 12),
                for (var d = 1; d <= L0Data.days(all.length); d++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: AppColors.washi,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
                      child: ListTile(
                        key: ValueKey('l0-day-$d'),
                        title: Text(L0Data.titleOf(d), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.sumi)),
                        subtitle: Text(
                          d == 1
                              ? trf('새 문장 {0}개', [L0Data.ofDay(all, d).length])
                              : trf('누적 복습 {0}문장 → 새 문장 {1}개', [L0Data.before(all, d).length, L0Data.ofDay(all, d).length]),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: _seen.contains(d)
                            ? const Icon(Icons.check_circle, color: AppColors.matcha)
                            : const Icon(Icons.chevron_right, color: AppColors.muted),
                        onTap: () async {
                          final day = d;
                          await openPane(context, (_) => L0DayScreen(day: day));
                          _load();
                        },
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// 하루 화면 — (2일차부터) 누적 복습 상자가 맨 위, 그 아래 새 문장.
class L0DayScreen extends StatefulWidget {
  final int day;
  const L0DayScreen({super.key, required this.day});
  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  List<L0Item>? _all;

  @override
  void initState() {
    super.initState();
    Usage.l0Day(widget.day);
    L0Progress.markDay(widget.day);
    L0Data.load().then((a) {
      if (mounted) setState(() => _all = a);
    });
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    final today = all == null ? const <L0Item>[] : L0Data.ofDay(all, widget.day);
    final before = all == null ? const <L0Item>[] : L0Data.before(all, widget.day);
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(L0Data.titleOf(widget.day)), actions: const [KoReadingToggleAction()]),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
              children: [
                if (before.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.ai)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(tr('누적 복습'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                      const SizedBox(height: 4),
                      Text(trf('어제까지 배운 {0}문장을 먼저 복습해요. 한국어 뜻을 보고 말해 본 뒤, 아는 문장만 체크하세요.', [before.length]),
                          style: const TextStyle(fontSize: 12.5, color: AppColors.sumiLight, height: 1.45)),
                      const SizedBox(height: 10),
                      FilledButton(
                        key: const ValueKey('l0-review'),
                        style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(44)),
                        onPressed: () => openFull(context, (_) => L0ReviewScreen(items: before)),
                        child: Text(tr('복습 시작')),
                      ),
                    ]),
                  ),
                Text(trf('새 문장 {0}개 — 누르면 소리가 나요', [today.length]),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.sumiLight)),
                const SizedBox(height: 8),
                for (final s in today) _SentenceTile(s),
              ],
            ),
    );
  }
}

class _SentenceTile extends StatelessWidget {
  final L0Item s;
  const _SentenceTile(this.s);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: AppColors.washi,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _say(s.pl),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.pl, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                    KoReadingText(s.rd, style: const TextStyle(fontSize: 12.5, color: AppColors.ai)),
                    const SizedBox(height: 2),
                    Text(s.ko, style: const TextStyle(fontSize: 14, color: AppColors.sumiLight)),
                  ]),
                ),
                const Icon(Icons.volume_up, size: 20, color: AppColors.muted),
              ]),
            ),
          ),
        ),
      );
}

/// 누적 복습 — 한국어 뜻을 보고 말해 본 뒤 답을 열고, 아는 문장만 체크한다. 언제든 「달성률 보기」로 끝낸다.
class L0ReviewScreen extends StatefulWidget {
  final List<L0Item> items;
  const L0ReviewScreen({super.key, required this.items});
  @override
  State<L0ReviewScreen> createState() => _L0ReviewScreenState();
}

class _L0ReviewScreenState extends State<L0ReviewScreen> {
  late final List<L0Item> _q = [...widget.items]..shuffle();
  final Set<String> _checked = {};
  int _i = 0;
  bool _open = false;
  List<String>? _cheer;
  int _pct = 0;

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _finish(int reviewed) async {
    final ids = _q.take(reviewed).map((e) => e.id).toSet();
    final lines = await L0Progress.record(ids, _checked);
    if (mounted) {
      setState(() {
        _pct = ids.isEmpty ? 0 : (_checked.length * 100 / ids.length).floor();
        _cheer = lines;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _cheer;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(done != null ? tr('누적 복습 끝') : '${tr('누적 복습')} ${_i + 1} / ${_q.length}')),
      body: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset(context)),
        child: done != null ? _result(done) : _card(),
      ),
    );
  }

  Widget _result(List<String> lines) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 12),
        _meter(_pct),
        const SizedBox(height: 18),
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(l, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi, height: 1.45)),
          ),
        const Spacer(),
        FilledButton(
          key: const ValueKey('l0-done'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(48)),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr('새 문장 보러 가기')),
        ),
      ]);

  Widget _card() {
    final s = _q[_i];
    final on = _checked.contains(s.id);
    final last = _i + 1 >= _q.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: Center(
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(s.ko, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.35)),
              const SizedBox(height: 22),
              if (_open) ...[
                Text(s.pl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ai, height: 1.35)),
                KoReadingText(s.rd, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
                IconButton(tooltip: tr('듣기'), onPressed: () => _say(s.pl), icon: const Icon(Icons.volume_up, color: AppColors.ai)),
              ] else
                OutlinedButton(
                  key: const ValueKey('l0-open'),
                  onPressed: () {
                    setState(() => _open = true);
                    _say(s.pl);
                  },
                  child: Text(tr('말해 보고 답 보기')),
                ),
            ]),
          ),
        ),
      ),
      if (_open)
        CheckboxListTile(
          key: const ValueKey('l0-check'),
          value: on,
          activeColor: AppColors.matcha,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(tr('말할 수 있어요'), style: const TextStyle(fontWeight: FontWeight.w700)),
          onChanged: (v) => setState(() => v == true ? _checked.add(s.id) : _checked.remove(s.id)),
        ),
      FilledButton(
        key: const ValueKey('l0-next'),
        style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(48)),
        onPressed: !_open
            ? null
            : () => last
                ? _finish(_q.length)
                : setState(() {
                    _i++;
                    _open = false;
                  }),
        child: Text(last ? tr('달성률 보기') : tr('다음')),
      ),
      if (!last)
        TextButton(
          key: const ValueKey('l0-stop'),
          onPressed: () => _finish(_open ? _i + 1 : _i),
          child: Text(tr('여기까지 하고 달성률 보기')),
        ),
    ]);
  }
}
