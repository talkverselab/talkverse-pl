import 'dart:convert';
import 'dart:math';

import '../core/prefs.dart';
import 'dialogue_service.dart';

/// 토크버스 커리큘럼 — 전 언어 공통 기준 `~/talkverse/CURRICULUM_SPEC.md`(2026-11-22, uk 정함).
/// 회화 레벨에서 다이얼로그를 골라 코스를 만들고 → 편마다 연습·확인 문제 → 간격 반복 복습(1·3·7일) →
/// 코스 시험 80% 이상이면 통과. 하루 목표 = 새 편 1·2·3 + 복습.
/// 저장: 기기(Prefs, 논리 키 `curriculum_v1` — 통합 앱에서는 언어 접두가 붙는다).
/// 형식은 문서 §7 그대로이고, 오늘 진행을 세려고 `today:{day,newDone,reviewDone}` 만 더했다.
class CurriculumCourse {
  String id;
  List<String> dialogueIds;
  List<String> practiced;
  List<int> examScores;
  String? passedAt;
  CurriculumCourse({required this.id, required this.dialogueIds, List<String>? practiced, List<int>? examScores, this.passedAt})
      : practiced = practiced ?? [],
        examScores = examScores ?? [];

  bool get allPracticed => dialogueIds.every(practiced.contains);

  Map<String, dynamic> toJson() => {'id': id, 'dialogueIds': dialogueIds, 'practiced': practiced, 'examScores': examScores, 'passedAt': passedAt};
  factory CurriculumCourse.fromJson(Map<String, dynamic> j) => CurriculumCourse(
        id: '${j['id']}',
        dialogueIds: [for (final e in (j['dialogueIds'] as List? ?? const [])) '$e'],
        practiced: [for (final e in (j['practiced'] as List? ?? const [])) '$e'],
        examScores: [for (final e in (j['examScores'] as List? ?? const [])) (e as num).toInt()],
        passedAt: j['passedAt'] as String?,
      );
}

class ReviewItem {
  final String lineId; // <편id>#<턴 번호>
  String due; // yyyy-mm-dd
  int step; // 0 = 1일, 1 = 3일, 2 = 7일
  ReviewItem(this.lineId, this.due, this.step);
  Map<String, dynamic> toJson() => {'lineId': lineId, 'due': due, 'step': step};
  factory ReviewItem.fromJson(Map<String, dynamic> j) => ReviewItem('${j['lineId']}', '${j['due']}', (j['step'] as num?)?.toInt() ?? 0);
}

class CurriculumState {
  String? level;
  String dailyGoal; // light | normal | focus
  CurriculumCourse? course;
  List<String> passedDialogues;
  List<ReviewItem> review;
  int streakCount;
  String? streakLastDay;
  String? todayDay;
  int newDone;
  int reviewDone;

  CurriculumState({
    this.level,
    this.dailyGoal = 'normal',
    this.course,
    List<String>? passedDialogues,
    List<ReviewItem>? review,
    this.streakCount = 0,
    this.streakLastDay,
    this.todayDay,
    this.newDone = 0,
    this.reviewDone = 0,
  })  : passedDialogues = passedDialogues ?? [],
        review = review ?? [];

  Map<String, dynamic> toJson() => {
        'level': level,
        'dailyGoal': dailyGoal,
        'course': course?.toJson(),
        'passedDialogues': passedDialogues,
        'review': [for (final r in review) r.toJson()],
        'streak': {'count': streakCount, 'lastDay': streakLastDay},
        'today': {'day': todayDay, 'newDone': newDone, 'reviewDone': reviewDone},
      };

  factory CurriculumState.fromJson(Map<String, dynamic> j) {
    final s = (j['streak'] as Map?) ?? const {};
    final t = (j['today'] as Map?) ?? const {};
    return CurriculumState(
      level: j['level'] as String?,
      dailyGoal: j['dailyGoal'] as String? ?? 'normal',
      course: j['course'] is Map ? CurriculumCourse.fromJson((j['course'] as Map).cast<String, dynamic>()) : null,
      passedDialogues: [for (final e in (j['passedDialogues'] as List? ?? const [])) '$e'],
      review: [for (final e in (j['review'] as List? ?? const [])) if (e is Map) ReviewItem.fromJson(e.cast<String, dynamic>())],
      streakCount: (s['count'] as num?)?.toInt() ?? 0,
      streakLastDay: s['lastDay'] as String?,
      todayDay: t['day'] as String?,
      newDone: (t['newDone'] as num?)?.toInt() ?? 0,
      reviewDone: (t['reviewDone'] as num?)?.toInt() ?? 0,
    );
  }
}

/// 문제 한 개 — 뜻 고르기(4지선다) 또는 빈칸 낱말 고르기.
class CurriculumQuestion {
  final String lineId;
  final String dialogueId;
  final String kind; // meaning | blank
  final String prompt; // 폴란드어 문장(빈칸이면 ＿＿＿ 자리)
  final String hint; // 한국어 뜻(빈칸 문제에서 보임)
  final List<String> options;
  final int answer;
  const CurriculumQuestion({required this.lineId, required this.dialogueId, required this.kind, required this.prompt, required this.hint, required this.options, required this.answer});
}

class Curriculum {
  static const storeKey = 'curriculum_v1';
  static const passPercent = 80;
  static const intervals = [1, 3, 7];
  static const courseSizes = [3, 5, 10];
  static const goals = {'light': 1, 'normal': 2, 'focus': 3};
  static const maxPracticeQuestions = 10;
  static const maxExamQuestions = 30;
  static const minExamPerDialogue = 3;
  static const maxReviewPerSession = 20;

  // ── 순수 규칙(테스트 대상) ──

  /// 점수 = 정답 수 / 문제 수, 소수점 버림(%).
  static int score(int correct, int total) => total <= 0 ? 0 : (correct * 100) ~/ total;
  static bool passed(int score) => score >= passPercent;

  static String day(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static DateTime parseDay(String s) {
    final p = s.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  static String addDays(String d, int n) {
    final t = parseDay(d);
    return day(DateTime(t.year, t.month, t.day + n));
  }

  /// 새로 대기열에 넣을 때: 1일 뒤.
  static ReviewItem enqueue(String lineId, String today) => ReviewItem(lineId, addDays(today, intervals[0]), 0);

  /// 복습 답 처리 — 맞히면 다음 간격(1→3→7, 7일 단계를 맞히면 졸업 = null), 틀리면 1일로.
  static ReviewItem? answerReview(ReviewItem r, bool correct, String today) {
    if (!correct) return ReviewItem(r.lineId, addDays(today, intervals[0]), 0);
    final next = r.step + 1;
    if (next >= intervals.length) return null;
    return ReviewItem(r.lineId, addDays(today, intervals[next]), next);
  }

  /// 대기열에 줄 넣기(이미 있으면 틀린 것만 1일로 되돌림).
  static void addToQueue(List<ReviewItem> q, String lineId, String today, {bool wrong = false}) {
    final i = q.indexWhere((r) => r.lineId == lineId);
    if (i < 0) {
      q.add(enqueue(lineId, today));
    } else if (wrong) {
      q[i] = enqueue(lineId, today);
    }
  }

  static List<ReviewItem> dueReviews(List<ReviewItem> q, String today) => q.where((r) => r.due.compareTo(today) <= 0).toList();

  /// 연속 일수: 오늘 분량을 끝낸 날 부른다.
  static void markDayDone(CurriculumState s, String today) {
    if (s.streakLastDay == today) return;
    s.streakCount = (s.streakLastDay != null && addDays(s.streakLastDay!, 1) == today) ? s.streakCount + 1 : 1;
    s.streakLastDay = today;
  }

  /// 날짜가 바뀌었으면 오늘 칸을 비운다.
  static void rollDay(CurriculumState s, String today) {
    if (s.todayDay == today) return;
    s.todayDay = today;
    s.newDone = 0;
    s.reviewDone = 0;
  }

  static int newTarget(CurriculumState s) => goals[s.dailyGoal] ?? 2;

  /// 시험 문제 수(편당): 30 을 편 수로 나눈 몫, 최소 3.
  static int examPerDialogue(int n) => n <= 0 ? 0 : max(minExamPerDialogue, maxExamQuestions ~/ n);

  /// 추천으로 채우기: 아직 통과하지 않은 편에서 주제가 겹치지 않게 돌아가며.
  static List<String> recommend(List<Dialogue> levelDialogues, Set<String> passed, int n, {Set<String> already = const {}}) {
    final pick = <String>[...already];
    final byIsland = <String, List<Dialogue>>{};
    for (final d in levelDialogues) {
      if (passed.contains(d.id) || pick.contains(d.id)) continue;
      byIsland.putIfAbsent(d.island, () => []).add(d);
    }
    final islands = byIsland.keys.toList();
    var round = 0;
    while (pick.length < n && byIsland.values.any((l) => l.length > round)) {
      for (final isl in islands) {
        final l = byIsland[isl]!;
        if (round < l.length && pick.length < n) pick.add(l[round].id);
      }
      round++;
    }
    // 남은 편이 모자라면 통과한 편으로 채움(다시 고를 수 있다)
    for (final d in levelDialogues) {
      if (pick.length >= n) break;
      if (!pick.contains(d.id)) pick.add(d.id);
    }
    return pick.take(n).toList();
  }

  // ── 문제 만들기 ──

  static String lineId(Dialogue d, DialogueTurn t) => '${d.id}#${t.num}';

  // 「{name}」 같은 자리 표시는 낱말로 치지 않는다
  static final _word = RegExp(r"(?<!\{)[\p{L}'-]+(?!\})", unicode: true);

  /// 그 편의 줄로 문제를 만든다(줄 수만큼, 최대 [limit]). 짝수 줄 = 뜻 고르기, 홀수 줄 = 빈칸.
  static List<CurriculumQuestion> questionsFor(Dialogue d, {required bool female, required List<Dialogue> pool, int limit = maxPracticeQuestions, Random? rnd, Set<String>? onlyLines}) {
    final r = rnd ?? Random();
    var turns = d.turns.where((t) => t.tl.trim().isNotEmpty && t.ko.trim().isNotEmpty).toList();
    if (onlyLines != null) turns = turns.where((t) => onlyLines.contains(lineId(d, t))).toList();
    turns.shuffle(r);
    final out = <CurriculumQuestion>[];
    for (final t in turns) {
      if (out.length >= limit) break;
      final q = (out.length.isOdd ? _blank(d, t, female, pool, r) : null) ?? _meaning(d, t, female, pool, r);
      if (q != null) out.add(q);
    }
    return out;
  }

  /// 줄 하나로 문제 하나(복습용) — 뜻 고르기 먼저, 안 되면 빈칸.
  static CurriculumQuestion? questionForLine(Dialogue d, DialogueTurn t, {required bool female, required List<Dialogue> pool, Random? rnd}) {
    final r = rnd ?? Random();
    return _meaning(d, t, female, pool, r) ?? _blank(d, t, female, pool, r);
  }

  static CurriculumQuestion? _meaning(Dialogue d, DialogueTurn t, bool female, List<Dialogue> pool, Random r) {
    final right = t.ko.trim();
    final others = <String>{};
    for (final o in [...d.turns]..shuffle(r)) {
      final k = o.ko.trim();
      if (k.isNotEmpty && k != right) others.add(k);
    }
    if (others.length < 3) {
      for (final pd in [...pool]..shuffle(r)) {
        for (final o in pd.turns) {
          final k = o.ko.trim();
          if (k.isNotEmpty && k != right) others.add(k);
        }
        if (others.length >= 12) break;
      }
    }
    if (others.length < 3) return null;
    final opts = [right, ...others.take(3)]..shuffle(r);
    return CurriculumQuestion(lineId: lineId(d, t), dialogueId: d.id, kind: 'meaning', prompt: t.textFor(female), hint: '', options: opts, answer: opts.indexOf(right));
  }

  static CurriculumQuestion? _blank(Dialogue d, DialogueTurn t, bool female, List<Dialogue> pool, Random r) {
    final text = t.textFor(female);
    final words = _word.allMatches(text).where((m) => m.group(0)!.length >= 3).toList();
    if (words.isEmpty) return null;
    words.sort((a, b) => b.group(0)!.length.compareTo(a.group(0)!.length));
    final m = words[r.nextInt(min(2, words.length))];
    final right = m.group(0)!;
    final lower = right.toLowerCase();
    final others = <String>{};
    for (final src in [d, ...([...pool]..shuffle(r)).take(6)]) {
      for (final o in src.turns) {
        for (final w in _word.allMatches(o.tl)) {
          final s = w.group(0)!;
          if (s.length >= 3 && s.toLowerCase() != lower) others.add(s);
        }
      }
      if (others.length >= 12) break;
    }
    if (others.length < 3) return null;
    final opts = [right, ...(others.toList()..shuffle(r)).take(3)]..shuffle(r);
    final prompt = text.replaceRange(m.start, m.end, '＿＿＿');
    return CurriculumQuestion(lineId: lineId(d, t), dialogueId: d.id, kind: 'blank', prompt: prompt, hint: t.ko, options: opts, answer: opts.indexOf(right));
  }

  // ── 저장 ──

  static Future<CurriculumState> load() async {
    try {
      final raw = (await Prefs.getInstance()).getString(storeKey);
      if (raw != null && raw.isNotEmpty) return CurriculumState.fromJson(json.decode(raw) as Map<String, dynamic>);
    } catch (_) {}
    return CurriculumState();
  }

  static Future<void> save(CurriculumState s) async => (await Prefs.getInstance()).setString(storeKey, json.encode(s.toJson()));
}
