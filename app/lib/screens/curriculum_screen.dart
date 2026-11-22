import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/curriculum.dart';
import '../services/dialogue_service.dart';
import '../services/learner_prefs.dart';
import '../services/tts_service.dart';

/// 토크버스 커리큘럼 메뉴(2026-11-22, 전 언어 공통 기준 `~/talkverse/CURRICULUM_SPEC.md`).
/// 레벨 고르기 → 다이얼로그 3·5·10편 고르기(코스) → 편마다 듣기·따라 말하기·확인 문제 → 복습(1·3·7일) →
/// 코스 시험 80% 이상 통과 → 다음 코스. 기존 화면은 건드리지 않는 새 메뉴.
class CurriculumScreen extends StatefulWidget {
  const CurriculumScreen({super.key});

  @override
  State<CurriculumScreen> createState() => _CurriculumScreenState();
}

class _CurriculumScreenState extends State<CurriculumScreen> {
  CurriculumState? _s;
  bool _pickLevel = false;
  bool _confirmNew = false;
  int _size = 5;
  final Set<String> _picked = {};

  String get _today => Curriculum.day(DateTime.now());
  DialogueService get _ds => DialogueService.instance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _ds.ensureLoaded();
    final s = await Curriculum.load();
    Curriculum.rollDay(s, _today);
    if (!mounted) return;
    setState(() {
      _s = s;
      _pickLevel = s.level == null;
    });
  }

  Future<void> _save() async {
    final s = _s!;
    final review = Curriculum.dueReviews(s.review, _today).length;
    if (review == 0 && s.newDone >= Curriculum.newTarget(s)) Curriculum.markDayDone(s, _today);
    await Curriculum.save(s);
    if (mounted) setState(() {});
  }

  List<Dialogue> _levelDialogues(String level) => _ds.list(region: level);

  // ── 동작 ──

  void _chooseLevel(String level) {
    final s = _s!;
    setState(() {
      if (s.level != level && s.course != null && s.course!.passedAt == null) {
        _confirmNew = false;
      }
      s.level = level;
      _pickLevel = false;
      _picked.clear();
    });
    _save();
  }

  void _recommend() {
    final s = _s!;
    setState(() {
      final ids = Curriculum.recommend(_levelDialogues(s.level!), s.passedDialogues.toSet(), _size);
      _picked
        ..clear()
        ..addAll(ids);
    });
  }

  void _startCourse() {
    final s = _s!;
    final order = {for (final (i, d) in _levelDialogues(s.level!).indexed) d.id: i};
    final ids = _picked.toList()..sort((a, b) => (order[a] ?? 0).compareTo(order[b] ?? 0));
    s.course = CurriculumCourse(id: '${s.level}-${DateTime.now().millisecondsSinceEpoch}', dialogueIds: ids);
    _picked.clear();
    _confirmNew = false;
    _save();
  }

  void _dropCourse() {
    setState(() {
      _s!.course = null;
      _confirmNew = false;
    });
    _save();
  }

  Future<void> _practice(Dialogue d) async {
    final s = _s!;
    final res = await openFull<List<(CurriculumQuestion, bool)>>(context, (_) => _PracticeScreen(dialogue: d, pool: _levelDialogues(d.region)));
    if (res == null || !mounted) return;
    final c = s.course;
    if (c != null && !c.practiced.contains(d.id)) {
      c.practiced.add(d.id);
      s.newDone++;
    }
    for (final t in d.turns) {
      if (t.tl.trim().isNotEmpty && t.ko.trim().isNotEmpty) Curriculum.addToQueue(s.review, Curriculum.lineId(d, t), _today);
    }
    for (final (q, ok) in res) {
      if (!ok) Curriculum.addToQueue(s.review, q.lineId, _today, wrong: true);
    }
    await _save();
  }

  Future<void> _review() async {
    final s = _s!;
    final due = Curriculum.dueReviews(s.review, _today)..sort((a, b) => a.due.compareTo(b.due));
    final female = LearnerPrefs.isFemale;
    final rnd = Random();
    final qs = <CurriculumQuestion>[];
    for (final r in due) {
      if (qs.length >= Curriculum.maxReviewPerSession) break;
      final parts = r.lineId.split('#');
      final d = _ds.byId(parts.first);
      final t = d?.turns.where((t) => '${t.num}' == parts.last).firstOrNull;
      if (d == null || t == null) {
        s.review.removeWhere((x) => x.lineId == r.lineId); // 원고에서 빠진 줄
        continue;
      }
      final q = Curriculum.questionForLine(d, t, female: female, pool: _levelDialogues(d.region), rnd: rnd);
      if (q != null) qs.add(q);
    }
    if (qs.isEmpty) {
      await _save();
      return;
    }
    final res = await openFull<List<(CurriculumQuestion, bool)>>(context, (_) => _QuizScreen(title: tr('오늘 복습'), questions: qs));
    if (res == null || !mounted) return;
    for (final (q, ok) in res) {
      final i = s.review.indexWhere((x) => x.lineId == q.lineId);
      if (i < 0) continue;
      final next = Curriculum.answerReview(s.review[i], ok, _today);
      if (next == null) {
        s.review.removeAt(i);
      } else {
        s.review[i] = next;
      }
      s.reviewDone++;
    }
    await _save();
  }

  Future<void> _exam() async {
    final s = _s!;
    final c = s.course!;
    final female = LearnerPrefs.isFemale;
    final rnd = Random();
    final per = Curriculum.examPerDialogue(c.dialogueIds.length);
    final qs = <CurriculumQuestion>[];
    for (final id in c.dialogueIds) {
      final d = _ds.byId(id);
      if (d == null) continue;
      qs.addAll(Curriculum.questionsFor(d, female: female, pool: _levelDialogues(d.region), limit: per, rnd: rnd));
    }
    qs.shuffle(rnd);
    if (qs.length > Curriculum.maxExamQuestions) qs.removeRange(Curriculum.maxExamQuestions, qs.length);
    final res = await openFull<List<(CurriculumQuestion, bool)>>(context, (_) => _QuizScreen(title: tr('코스 시험'), questions: qs, exam: true));
    if (res == null || !mounted) return;
    final correct = res.where((e) => e.$2).length;
    final score = Curriculum.score(correct, res.length);
    c.examScores.add(score);
    if (Curriculum.passed(score)) {
      c.passedAt = _today;
      for (final id in c.dialogueIds) {
        if (!s.passedDialogues.contains(id)) s.passedDialogues.add(id);
      }
      // 레벨의 편을 모두 통과하면 다음 레벨
      final lv = s.level!;
      if (_levelDialogues(lv).every((d) => s.passedDialogues.contains(d.id))) {
        final regions = _ds.regions;
        final i = regions.indexOf(lv);
        if (i >= 0 && i + 1 < regions.length) s.level = regions[i + 1];
      }
    } else {
      // 틀린 편만 다시 연습
      final wrongDs = res.where((e) => !e.$2).map((e) => e.$1.dialogueId).toSet();
      c.practiced.removeWhere(wrongDs.contains);
    }
    for (final (q, ok) in res) {
      if (!ok) Curriculum.addToQueue(s.review, q.lineId, _today, wrong: true);
    }
    await _save();
  }

  // ── 화면 ──

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return Scaffold(
      backgroundColor: AppColors.calDeep,
      appBar: AppBar(title: Text(tr('토크버스 커리큘럼')), backgroundColor: AppColors.cal, foregroundColor: AppColors.tinta, elevation: 0),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
              children: _pickLevel || s.level == null ? _levelPicker(s) : _courseHome(s),
            ),
    );
  }

  List<Widget> _levelPicker(CurriculumState s) {
    final regions = _ds.regions;
    return [
      Text(tr('회화 레벨을 고르세요'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.tinta)),
      const SizedBox(height: 4),
      Text(tr('처음이면 가장 낮은 레벨부터 권해요'), style: const TextStyle(fontSize: 13, color: AppColors.tintaLight)),
      const SizedBox(height: 12),
      for (final (i, r) in regions.indexed)
        Card(
          color: AppColors.cal,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: s.level == r ? AppColors.rojo : AppColors.gualda)),
          child: ListTile(
            title: Text('$r · ${tr(DialogueService.levelKo[r] ?? r)}', style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(trf('{0}편 · 통과 {1}', [_ds.count(r), _levelDialogues(r).where((d) => s.passedDialogues.contains(d.id)).length])),
            trailing: (s.level == null && i == 0) ? Chip(label: Text(tr('추천'))) : const Icon(Icons.chevron_right),
            onTap: () => _chooseLevel(r),
          ),
        ),
    ];
  }

  Widget _box({required Widget child}) => Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: AppColors.cal, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gualda)),
        child: child,
      );

  List<Widget> _courseHome(CurriculumState s) {
    final lv = s.level!;
    final due = Curriculum.dueReviews(s.review, _today).length;
    final target = Curriculum.newTarget(s);
    final newLeft = max(0, target - s.newDone);
    final total = s.reviewDone + due + target;
    final done = s.reviewDone + min(s.newDone, target);
    final finished = due == 0 && newLeft == 0;
    return [
      _box(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(trf('{0} · {1}', [lv, tr(DialogueService.levelKo[lv] ?? lv)]), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.tinta))),
            TextButton(onPressed: () => setState(() => _pickLevel = true), child: Text(tr('레벨 바꾸기'))),
          ]),
          Text(finished ? tr('오늘 분량 끝') : trf('오늘: 복습 {0} · 새 편 {1}', [due, newLeft]),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: finished ? AppColors.oliva : AppColors.rojo)),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: total == 0 ? 1 : done / total, minHeight: 6, color: AppColors.rojo, backgroundColor: AppColors.gualda)),
          const SizedBox(height: 6),
          Text(trf('연속 {0}일', [s.streakCount]), style: const TextStyle(fontSize: 12, color: AppColors.tintaLight)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, children: [
            for (final (k, label) in [('light', tr('가볍게')), ('normal', tr('보통')), ('focus', tr('집중'))])
              ChoiceChip(
                label: Text('$label · ${trf('새 편 {0}', [Curriculum.goals[k]])}'),
                selected: s.dailyGoal == k,
                onSelected: (_) {
                  s.dailyGoal = k;
                  _save();
                },
              ),
          ]),
          if (due > 0) ...[
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _review, icon: const Icon(Icons.replay), label: Text(trf('복습 시작 ({0})', [min(due, Curriculum.maxReviewPerSession)])))),
          ],
        ]),
      ),
      if (s.course == null) ..._coursePicker(s) else ..._courseView(s),
    ];
  }

  List<Widget> _coursePicker(CurriculumState s) {
    final list = _levelDialogues(s.level!);
    final passed = s.passedDialogues.toSet();
    return [
      Text(tr('코스 만들기 — 연습할 다이얼로그를 고르세요'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.tinta)),
      const SizedBox(height: 8),
      Row(children: [
        for (final n in Curriculum.courseSizes)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(label: Text(trf('{0}편', [n])), selected: _size == n, onSelected: (_) => setState(() {
                  _size = n;
                  if (_picked.length > n) _picked.removeAll(_picked.skip(n).toList());
                })),
          ),
        const Spacer(),
        TextButton(onPressed: _recommend, child: Text(tr('추천으로 채우기'))),
      ]),
      const SizedBox(height: 4),
      for (final d in list)
        CheckboxListTile(
          dense: true,
          value: _picked.contains(d.id),
          onChanged: (v) => setState(() {
            if (v == true && _picked.length < _size) {
              _picked.add(d.id);
            } else {
              _picked.remove(d.id);
            }
          }),
          title: Text('${d.emoji} ${d.title}', style: const TextStyle(fontSize: 14)),
          subtitle: Text('${tr(DialogueService.islandKo[d.island] ?? d.island)}${passed.contains(d.id) ? ' · ✓ ${tr('통과')}' : ''}', style: const TextStyle(fontSize: 12)),
        ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _picked.length == _size ? _startCourse : null,
        child: Text(trf('코스 시작 ({0}/{1})', [_picked.length, _size])),
      ),
    ];
  }

  List<Widget> _courseView(CurriculumState s) {
    final c = s.course!;
    final passedNow = c.passedAt != null;
    return [
      Row(children: [
        Expanded(child: Text(tr('지금 코스'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.tinta))),
        Text(trf('연습 {0}/{1}', [c.practiced.where(c.dialogueIds.contains).length, c.dialogueIds.length]), style: const TextStyle(fontSize: 12, color: AppColors.tintaLight)),
      ]),
      const SizedBox(height: 6),
      for (final id in c.dialogueIds)
        if (_ds.byId(id) case final d?)
          Card(
            elevation: 0,
            color: AppColors.cal,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.gualda)),
            child: ListTile(
              leading: Text(d.emoji, style: const TextStyle(fontSize: 22)),
              title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(c.practiced.contains(id) ? '✓ ${tr('연습 끝')}' : tr('연습하기')),
              trailing: Icon(c.practiced.contains(id) ? Icons.check_circle : Icons.play_circle, color: c.practiced.contains(id) ? AppColors.oliva : AppColors.rojo),
              onTap: () => _practice(d),
            ),
          ),
      const SizedBox(height: 8),
      if (c.examScores.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(trf('시험 점수: {0}', [c.examScores.map((e) => '$e%').join(' · ')]), style: const TextStyle(fontSize: 13, color: AppColors.tintaLight)),
        ),
      if (passedNow)
        _box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('🎉 ${tr('코스 통과!')}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.oliva)),
            const SizedBox(height: 8),
            FilledButton(onPressed: _dropCourse, child: Text(tr('다음 코스 고르기'))),
          ]),
        )
      else if (c.allPracticed)
        FilledButton.icon(onPressed: _exam, icon: const Icon(Icons.flag), label: Text(trf('코스 시험 (통과 {0}%)', [Curriculum.passPercent])))
      else
        Text(tr('모든 편을 연습하면 코스 시험이 열려요'), style: const TextStyle(fontSize: 13, color: AppColors.tintaLight)),
      if (!passedNow) ...[
        const SizedBox(height: 16),
        if (!_confirmNew)
          OutlinedButton(onPressed: () => setState(() => _confirmNew = true), child: Text(tr('새 코스 시작')))
        else
          _box(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('지금 코스를 그만두고 새로 고를까요? 연습 기록과 복습은 남아요.'), style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 8),
              Row(children: [
                TextButton(onPressed: () => setState(() => _confirmNew = false), child: Text(tr('계속하기'))),
                const Spacer(),
                FilledButton(onPressed: _dropCourse, child: Text(tr('그만두고 새로'))),
              ]),
            ]),
          ),
      ],
    ];
  }
}

/// 편 연습: 1 듣기·읽기(줄마다 뜻) → 2 따라 말하기(선택, 줄 반복) → 3 확인 문제.
class _PracticeScreen extends StatefulWidget {
  final Dialogue dialogue;
  final List<Dialogue> pool;
  const _PracticeScreen({required this.dialogue, required this.pool});

  @override
  State<_PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<_PracticeScreen> {
  bool _showKo = true;
  int _playing = -1;
  int _session = 0;

  bool get _female => LearnerPrefs.isFemale;

  @override
  void dispose() {
    _session++;
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _say(DialogueTurn t) async {
    final text = LearnerPrefs.fill(t.textFor(_female));
    await TtsService.instance.speakAs(text, gender: widget.dialogue.voiceGender(t.speaker));
    // 녹음이 없는 줄 = 기기 TTS(11-22 전 언어 지시). 끝날 때까지 기다림(최대 20초)
    for (var i = 0; i < 100 && TtsService.instance.isSpeaking(text); i++) {
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  Future<void> _playFrom(int start, {int repeat = 1, bool single = false}) async {
    final my = ++_session;
    final turns = widget.dialogue.turns;
    for (var i = start; i < turns.length; i++) {
      for (var k = 0; k < repeat; k++) {
        if (!mounted || my != _session) return;
        setState(() => _playing = i);
        await _say(turns[i]);
        await Future.delayed(const Duration(milliseconds: 600));
      }
      if (single) break;
    }
    if (mounted && my == _session) setState(() => _playing = -1);
  }

  void _stop() {
    _session++;
    TtsService.instance.stop();
    setState(() => _playing = -1);
  }

  Future<void> _quiz() async {
    _stop();
    final qs = Curriculum.questionsFor(widget.dialogue, female: _female, pool: widget.pool);
    final res = await openFull<List<(CurriculumQuestion, bool)>>(context, (_) => _QuizScreen(title: tr('확인 문제'), questions: qs));
    if (res != null && mounted) Navigator.of(context).pop(res);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dialogue;
    return Scaffold(
      backgroundColor: AppColors.calDeep,
      appBar: AppBar(
        title: Text('${d.emoji} ${d.title}'),
        backgroundColor: AppColors.cal,
        foregroundColor: AppColors.tinta,
        elevation: 0,
        actions: [
          IconButton(tooltip: tr('뜻 보기'), icon: Icon(_showKo ? Icons.translate : Icons.translate_outlined, color: _showKo ? AppColors.rojo : AppColors.tintaLight), onPressed: () => setState(() => _showKo = !_showKo)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          if (d.sceneShown.isNotEmpty) Text(d.sceneShown, style: const TextStyle(fontSize: 13, color: AppColors.tintaLight)),
          const SizedBox(height: 8),
          Text(tr('1 듣기·읽기 → 2 따라 말하기(줄 옆 🔁, 선택) → 3 확인 문제'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.rojo)),
          const SizedBox(height: 8),
          for (final (i, t) in d.turns.indexed)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              decoration: BoxDecoration(
                color: _playing == i ? AppColors.kinBright.withValues(alpha: 0.35) : AppColors.cal,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _playing == i ? AppColors.beni : AppColors.gualda),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(d.speakerName(t.speaker), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.tintaLight)),
                    Text(LearnerPrefs.fill(t.textFor(_female)), style: const TextStyle(fontSize: 16, color: AppColors.tinta)),
                    if (_showKo && t.ko.isNotEmpty) Text(LearnerPrefs.fill(t.ko, ko: true), style: const TextStyle(fontSize: 13, color: AppColors.tintaLight)),
                  ]),
                ),
                IconButton(icon: const Icon(Icons.volume_up, size: 20), onPressed: () => _playFrom(i, single: true)),
                IconButton(tooltip: tr('3번 따라 말하기'), icon: const Icon(Icons.repeat, size: 20), onPressed: () => _playFrom(i, repeat: 3, single: true)),
              ]),
            ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + bottomInset(context)),
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _playing >= 0 ? _stop : () => _playFrom(0),
              icon: Icon(_playing >= 0 ? Icons.stop : Icons.play_arrow),
              label: Text(_playing >= 0 ? tr('멈춤') : tr('전체 듣기')),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: FilledButton(onPressed: _quiz, child: Text(tr('확인 문제')))),
        ]),
      ),
    );
  }
}

/// 문제 풀이(확인 문제·복습·코스 시험 공용). 끝나면 (문제, 맞힘) 목록을 돌려준다.
class _QuizScreen extends StatefulWidget {
  final String title;
  final List<CurriculumQuestion> questions;
  final bool exam;
  const _QuizScreen({required this.title, required this.questions, this.exam = false});

  @override
  State<_QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<_QuizScreen> {
  int _i = 0;
  int? _chosen;
  final List<(CurriculumQuestion, bool)> _res = [];

  void _choose(int k) {
    if (_chosen != null) return;
    final q = widget.questions[_i];
    setState(() {
      _chosen = k;
      _res.add((q, k == q.answer));
    });
  }

  void _next() => setState(() {
        _i++;
        _chosen = null;
      });

  @override
  Widget build(BuildContext context) {
    final qs = widget.questions;
    final done = _i >= qs.length;
    return Scaffold(
      backgroundColor: AppColors.calDeep,
      appBar: AppBar(title: Text(widget.title), backgroundColor: AppColors.cal, foregroundColor: AppColors.tinta, elevation: 0),
      body: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset(context)),
        child: qs.isEmpty
            ? Center(child: TextButton(onPressed: () => Navigator.of(context).pop(_res), child: Text(tr('문제를 만들 줄이 없어요 · 돌아가기'))))
            : done
                ? _result()
                : _question(qs[_i]),
      ),
    );
  }

  Widget _result() {
    final correct = _res.where((e) => e.$2).length;
    final score = Curriculum.score(correct, _res.length);
    final pass = Curriculum.passed(score);
    return Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('$score%', textAlign: TextAlign.center, style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: pass ? AppColors.oliva : AppColors.beni)),
      Text(trf('{0} / {1} 정답', [correct, _res.length]), textAlign: TextAlign.center),
      if (widget.exam) ...[
        const SizedBox(height: 8),
        Text(pass ? tr('통과! 다음 코스로 넘어가요') : trf('{0}% 이상이면 통과 — 틀린 편만 다시 연습해요', [Curriculum.passPercent]), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
      const SizedBox(height: 20),
      FilledButton(onPressed: () => Navigator.of(context).pop(_res), child: Text(tr('끝'))),
    ]);
  }

  Widget _question(CurriculumQuestion q) {
    final chosen = _chosen;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LinearProgressIndicator(value: _i / widget.questions.length, color: AppColors.rojo, backgroundColor: AppColors.gualda),
      const SizedBox(height: 14),
      Text(q.kind == 'meaning' ? tr('뜻을 고르세요') : tr('빈칸에 들어갈 낱말을 고르세요'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.rojo)),
      const SizedBox(height: 8),
      Text(LearnerPrefs.fill(q.prompt), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.tinta)),
      if (q.hint.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(LearnerPrefs.fill(q.hint, ko: true), style: const TextStyle(fontSize: 14, color: AppColors.tintaLight)),
      ],
      const SizedBox(height: 16),
      for (final (k, o) in q.options.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              backgroundColor: chosen == null
                  ? AppColors.cal
                  : k == q.answer
                      ? AppColors.oliva.withValues(alpha: 0.15)
                      : (k == chosen ? AppColors.beni.withValues(alpha: 0.15) : AppColors.cal),
            ),
            onPressed: () => _choose(k),
            child: Text(LearnerPrefs.fill(o, ko: true), style: const TextStyle(fontSize: 15, color: AppColors.tinta)),
          ),
        ),
      const Spacer(),
      if (chosen != null) FilledButton(onPressed: _next, child: Text(_i + 1 >= widget.questions.length ? tr('결과 보기') : tr('다음'))),
    ]);
  }
}

/// 홈 카드: 「오늘: 복습 N · 새 편 N」·진행 막대·연속 일수. 누르면 커리큘럼.
class CurriculumHomeCard extends StatefulWidget {
  const CurriculumHomeCard({super.key});

  @override
  State<CurriculumHomeCard> createState() => _CurriculumHomeCardState();
}

class _CurriculumHomeCardState extends State<CurriculumHomeCard> {
  CurriculumState? _s;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await Curriculum.load();
    Curriculum.rollDay(s, Curriculum.day(DateTime.now()));
    if (mounted) setState(() => _s = s);
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    final today = Curriculum.day(DateTime.now());
    String line;
    double ratio = 0;
    if (s == null || s.level == null) {
      line = tr('레벨을 고르고 다이얼로그 코스를 시작해요');
    } else {
      final due = Curriculum.dueReviews(s.review, today).length;
      final target = Curriculum.newTarget(s);
      final newLeft = max(0, target - s.newDone);
      final total = s.reviewDone + due + target;
      ratio = total == 0 ? 1 : (s.reviewDone + min(s.newDone, target)) / total;
      line = (due == 0 && newLeft == 0) ? '${tr('오늘 분량 끝')} · ${trf('연속 {0}일', [s.streakCount])}' : trf('오늘: 복습 {0} · 새 편 {1}', [due, newLeft]);
    }
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        await openPane(context, (_) => const CurriculumScreen());
        _load();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.cal, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.rojo.withValues(alpha: 0.5))),
        child: Row(children: [
          const Icon(Icons.school, color: AppColors.rojo, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${tr('토크버스 커리큘럼')}${s?.level != null ? ' · ${s!.level}' : ''}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.tinta)),
              const SizedBox(height: 2),
              Text(line, style: const TextStyle(fontSize: 12, color: AppColors.tintaLight)),
              if (s?.level != null) ...[
                const SizedBox(height: 6),
                ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: ratio, minHeight: 5, color: AppColors.rojo, backgroundColor: AppColors.gualda)),
              ],
            ]),
          ),
          const Icon(Icons.chevron_right, color: AppColors.tintaLight),
        ]),
      ),
    );
  }
}
