import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/ko_reading.dart';
import '../services/learner_prefs.dart';
import '../services/tts_service.dart';
import '../services/usage.dart';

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

  static Future<List<L0Item>> load() async {
    final female = LearnerPrefs.isFemale;
    if (_cache == null || _cacheFemale != female) {
      _cache = parse(await rootBundle.loadString(assetPath('assets/data/sentences/pl_l0_sentences.json')), female: female);
      _cacheFemale = female;
    }
    return _cache!;
  }

  static int days(int total) => (total + perDay - 1) ~/ perDay;
  static List<L0Item> ofDay(List<L0Item> all, int day) => all.skip((day - 1) * perDay).take(perDay).toList();
  static List<L0Item> before(List<L0Item> all, int day) => all.take((day - 1) * perDay).toList();
}

/// 기록 — 말할 수 있다고 체크한 문장, 새 문장을 본 날, 가장 높았던 달성률.
class L0Progress {
  static const _kKnown = 'l0_known_v1', _kDays = 'l0_days_v1', _kBest = 'l0_best_v1', _kRuns = 'l0_runs_v1';

  static Future<Set<String>> known() async => ((await Prefs.getInstance()).getStringList(_kKnown) ?? const []).toSet();
  static Future<Set<int>> seenDays() async =>
      ((await Prefs.getInstance()).getStringList(_kDays) ?? const []).map(int.parse).toSet();

  static Future<void> markDay(int day) async {
    final p = await Prefs.getInstance();
    final s = (p.getStringList(_kDays) ?? <String>[]).toSet()..add('$day');
    await p.setStringList(_kDays, s.toList());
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

/// 첫 화면 — 날짜 목록.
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
                  tr('폴란드 사람이 정말 많이 쓰는 문장이에요. 하루 20문장, 2일차부터는 누적 복습이 맨 위에 옵니다. 처음엔 달성률이 10%여도 괜찮아요.'),
                  style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5),
                ),
                const SizedBox(height: 12),
                _meter(() {
                  final learned = _seen.fold<int>(0, (n, d) => n + L0Data.ofDay(all, d).length);
                  return learned == 0 ? 0 : (_known.length * 100 / learned).floor().clamp(0, 100);
                }()),
                const SizedBox(height: 12),
                for (var d = 1; d <= L0Data.days(all.length); d++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: AppColors.washi,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
                      child: ListTile(
                        key: ValueKey('l0-day-$d'),
                        title: Text(trf('{0}일차', [d]), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.sumi)),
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
      appBar: AppBar(title: Text(trf('{0}일차', [widget.day])), actions: const [KoReadingToggleAction()]),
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
