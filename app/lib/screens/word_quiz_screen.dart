import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import '../widgets/leave_guard.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/tts_service.dart';

/// 단어 퀴즈 복습 — 일본어앱 빌드 110(외국어 단어 3단계 + 4지선다 퀴즈)을 폴란드어 단어 복습으로 옮김(2026-11-18).
/// 폴란드어에는 따로 외래어 표기가 없어서 표기 문제 대신 두 꼴: 「폴란드어 고르기」(한국어 → 폴란드어)와 「뜻 고르기」(폴란드어 → 한국어).
/// 3단계 = 핵심(앞 3주제) → 중급까지(앞 6주제) → 전체. 10문제, 보기 1~4, 틀린 단어는 다음 복습에 먼저.
const int kWordQuizSize = 10;
const String _kWrong = 'word_quiz_wrong';
const String _kAsset = 'assets/data/vocab/travel_words.json';

class QuizWord {
  final String tx, rd, ko;
  final int theme;
  const QuizWord(this.tx, this.rd, this.ko, this.theme);
}

class _Q {
  final QuizWord w;
  final bool pickPolish; // true = 한국어 보고 폴란드어 고르기
  final List<String> options;
  const _Q(this.w, this.pickPolish, this.options);
  String get answer => pickPolish ? w.tx : w.ko;
}

class WordQuizScreen extends StatefulWidget {
  final int? seed;
  const WordQuizScreen({super.key, this.seed});
  @override
  State<WordQuizScreen> createState() => _WordQuizScreenState();
}

class _WordQuizScreenState extends State<WordQuizScreen> {
  static const _stages = [(3, '핵심'), (6, '중급까지'), (99, '전체')];
  late final _rnd = Random(widget.seed);
  final List<QuizWord> _all = [];
  int _stage = 0;
  List<_Q>? _qs;
  int _i = 0;
  String? _picked;
  int _right = 0;
  final List<QuizWord> _missed = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = json.decode(await rootBundle.loadString(assetPath(_kAsset))) as Map<String, dynamic>;
      var ti = 0;
      for (final t in (d['themes'] as List? ?? const []).whereType<Map>()) {
        for (final s in (t['sections'] as List? ?? const []).whereType<Map>()) {
          for (final w in (s['words'] as List? ?? const []).whereType<Map>()) {
            final tx = '${w['tx'] ?? ''}', ko = '${w['ko'] ?? ''}';
            if (tx.isNotEmpty && ko.isNotEmpty) _all.add(QuizWord(tx, '${w['rd'] ?? ''}', UiLang.trWord(ko, tx), ti));
          }
        }
        ti++;
      }
    } catch (_) {}
    await _build();
  }

  Future<void> _build() async {
    final p = await Prefs.getInstance();
    final wrong = (p.getStringList(_kWrong) ?? const []).toSet();
    final limit = _stages[_stage].$1;
    final pool = <String, QuizWord>{
      for (final w in _all)
        if (w.theme < limit) w.tx: w,
    }.values.toList()..shuffle(_rnd);
    pool.sort((a, b) => (wrong.contains(b.tx) ? 1 : 0) - (wrong.contains(a.tx) ? 1 : 0));
    final picked = pool.take(kWordQuizSize).toList()..shuffle(_rnd);
    final qs = <_Q>[];
    for (var k = 0; k < picked.length; k++) {
      final w = picked[k];
      final polish = k.isEven;
      final others = ({
        for (final o in pool)
          if ((polish ? o.tx : o.ko) != (polish ? w.tx : w.ko) && o.ko != w.ko) polish ? o.tx : o.ko,
      }.toList()..shuffle(_rnd)).take(3);
      qs.add(_Q(w, polish, [polish ? w.tx : w.ko, ...others]..shuffle(_rnd)));
    }
    if (mounted) setState(() => _qs = qs);
  }

  Future<void> _record(String tx, bool ok) async {
    final p = await Prefs.getInstance();
    final s = (p.getStringList(_kWrong) ?? const []).toSet();
    ok ? s.remove(tx) : s.add(tx);
    await p.setStringList(_kWrong, s.toList());
  }

  void _restart({int? stage}) => setState(() {
    if (stage != null) _stage = stage;
    _qs = null;
    _i = 0;
    _picked = null;
    _right = 0;
    _missed.clear();
    _build();
  });

  @override
  Widget build(BuildContext context) {
    final qs = _qs;
    return LeaveGuard(
      active: qs != null && (_i > 0 || _picked != null) && _i < qs.length,
      child: Scaffold(
        backgroundColor: AppColors.washi,
        appBar: AppBar(title: Text(tr('단어 퀴즈'))),
        body: qs == null
            ? const Center(child: CircularProgressIndicator())
            : qs.isEmpty
            ? Center(child: Text(tr('단어를 불러오지 못했어요')))
            : _i >= qs.length
            ? _summary(qs.length)
            : _question(qs[_i], qs.length),
      ),
    );
  }

  Widget _stageChips() => Wrap(
    spacing: 8,
    children: [
      for (var k = 0; k < _stages.length; k++)
        ChoiceChip(
          key: ValueKey('wq-stage-$k'),
          label: Text('${k + 1}${tr('단계')} · ${tr(_stages[k].$2)}'),
          selected: _stage == k,
          onSelected: (_) => _restart(stage: k),
        ),
    ],
  );

  Widget _summary(int n) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 10),
          Text(
            trf('{0}문제 중 {1}개 맞힘', [n, _right]),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi),
          ),
          if (_missed.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(tr('틀린 단어 — 다음 복습에 먼저 나와요'), style: const TextStyle(fontSize: 12, color: AppColors.sumiLight)),
            const SizedBox(height: 6),
            for (final w in _missed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '${w.tx}  ·  ${w.ko}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.sumi),
                ),
              ),
          ],
          const SizedBox(height: 16),
          _stageChips(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(key: const ValueKey('wq-again'), onPressed: _restart, child: Text(tr('한 번 더'))),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: FilledButton.styleFrom(backgroundColor: AppColors.sumi),
                child: Text(tr('나가기')),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _question(_Q q, int n) {
    final w = q.w;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_i == 0 && _picked == null) ...[_stageChips(), const SizedBox(height: 10)],
          Text('${tr(q.pickPolish ? '폴란드어 고르기' : '뜻 고르기')} · ${_i + 1} / $n', style: const TextStyle(fontSize: 12, color: AppColors.sumiLight)),
          const SizedBox(height: 14),
          Text(
            q.pickPolish ? w.ko : w.tx,
            key: const ValueKey('wq-stem'),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.sumi),
          ),
          if (_picked != null && w.rd.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '${w.tx} · ${w.rd}',
              style: const TextStyle(fontSize: 13, color: AppColors.ai, fontWeight: FontWeight.w700),
            ),
          ],
          const SizedBox(height: 8),
          Text(tr(q.pickPolish ? '폴란드어로 맞는 것을 고르세요.' : '뜻으로 맞는 것을 고르세요.'), style: const TextStyle(fontSize: 14, color: AppColors.sumi)),
          const SizedBox(height: 14),
          for (var k = 0; k < q.options.length; k++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(
                key: ValueKey('wq-opt-$k'),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  backgroundColor: _picked == null ? null : (q.options[k] == q.answer ? const Color(0x3336A35B) : (q.options[k] == _picked ? const Color(0x33D83A3A) : null)),
                  side: BorderSide(color: _picked != null && q.options[k] == q.answer ? AppColors.matcha : AppColors.line, width: 1.4),
                ),
                onPressed: _picked != null
                    ? null
                    : () {
                        final ok = q.options[k] == q.answer;
                        TtsService.instance.speak(w.tx);
                        _record(w.tx, ok);
                        setState(() {
                          _picked = q.options[k];
                          ok ? _right++ : _missed.add(w);
                        });
                      },
                child: Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        '${k + 1}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumiLight),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        q.options[k],
                        style: TextStyle(fontSize: q.pickPolish ? 19 : 16, fontWeight: FontWeight.w800, color: AppColors.sumi),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_picked != null)
            FilledButton(
              key: const ValueKey('wq-next'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.sumi, minimumSize: const Size.fromHeight(48)),
              onPressed: () => setState(() {
                _i++;
                _picked = null;
              }),
              child: Text(tr('다음 →')),
            ),
        ],
      ),
    );
  }
}
