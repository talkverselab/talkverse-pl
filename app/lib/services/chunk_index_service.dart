import '../data/entitlement.dart';
import '../embed.dart';
import '../screens/episode_screen.dart';
import '../screens/grammar_lesson_screen.dart';
import 'speak_match.dart';
import '../core/l10n.dart';

/// 검색 대상 문장 — 회화 턴 + 문법 예문.
class IndexedSentence {
  final String tl; // 대상어
  final String rd; // 한글 독음
  final String ko; // 뜻
  final String source; // '회화 · 제목' | '문법 · 강의'
  final String gender; // TTS 음성
  final int? grammarStep; // 문법 예문이면 그 스텝(목록 차례, 0부터 — 문법 화면의 잠금과 같은 번호)
  const IndexedSentence(this.tl, this.rd, this.ko, this.source, this.gender, {this.grammarStep});

  /// 이용권이 없으면 잠긴 문법 스텝의 예문은 찾기에 나오지 않는다(12-29). 회화 줄은 무료인 옛 L1 묶음뿐이다.
  bool get open => grammarStep == null || !Entitlement.stepLocked(grammarStep!);
}

/// 청크 = 단어 1개 또는 이어진 단어 2~3개. 검색어가 들어간 청크별로 문장을 모은다.
class ChunkHit {
  final String chunk;
  final List<IndexedSentence> sentences;
  final bool byMeaning; // 뜻으로 찾은 묶음 — chunk 가 대상어가 아니라 검색어다
  const ChunkHit(this.chunk, this.sentences, {this.byMeaning = false});
}

/// 전 문장 청크 역인덱스 (언어 중립 — 띄어쓰기 단위).
class ChunkIndexService {
  ChunkIndexService._();
  static final ChunkIndexService instance = ChunkIndexService._();

  final List<IndexedSentence> _all = [];
  final Map<String, Set<int>> _index = {}; // 정규화 청크 → 문장 번호
  final Map<String, Map<String, int>> _surface = {}; // 정규화 청크 → 원형 빈도
  bool _loaded = false;

  List<IndexedSentence> get all => _all;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    await EpisodeCatalog.instance.ensureLoaded();
    final titles = {
      for (final m in EpisodeCatalog.instance.all) '${m.level}/${m.id}': m.title,
    };
    final turns = await appDb.select(appDb.turns).get();
    for (final t in turns) {
      _add(IndexedSentence(
        t.es,
        t.rd ?? '',
        t.ko ?? '',
        trf('회화 · {0}', [tr(titles['${t.level}/${t.episodeId}'] ?? t.level)]),
        EpisodeCatalog.instance.speaker(t.level, t.speaker).gender,
      ));
    }
    for (final (li, l) in (await GrammarLesson.loadAll()).indexed) {
      for (final p in l.patterns) {
        for (final ex in (p['examples'] as List? ?? const []).whereType<Map>()) {
          final tl = '${ex['tl'] ?? ''}';
          if (tl.isEmpty) continue;
          _add(IndexedSentence(tl, '${ex['rd'] ?? ''}', '${ex['ko'] ?? ''}',
              trf('문법 · {0}', [tr(l.title)]), 'female', grammarStep: li));
        }
      }
    }
    _loaded = true;
  }

  static final _wordRe = RegExp(r"[\p{L}\p{M}\p{N}'’-]+", unicode: true);

  void _add(IndexedSentence s) {
    final idx = _all.length;
    _all.add(s);
    final raw = _wordRe.allMatches(s.tl).map((m) => m.group(0)!).toList();
    for (var n = 1; n <= 3; n++) {
      for (var i = 0; i + n <= raw.length; i++) {
        final surface = raw.sublist(i, i + n).join(' ');
        final key = _norm(surface);
        if (key.isEmpty) continue;
        _index.putIfAbsent(key, () => {}).add(idx);
        final sf = _surface.putIfAbsent(key, () => {});
        sf[surface] = (sf[surface] ?? 0) + 1;
      }
    }
  }

  static String _norm(String s) => SpeakMatch.words(s).join(' ');

  static bool _hasHangul(String s) => RegExp(r'[가-힣]').hasMatch(s);

  String _display(String key) {
    final sf = _surface[key];
    if (sf == null || sf.isEmpty) return key;
    return (sf.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
  }

  /// 자주 나오는 단어 (검색 전 추천 칩).
  List<String> topWords(int n) {
    final open = _openIndex();
    final singles = open.entries.where((e) => !e.key.contains(' ') && e.key.length > 1).toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    return [for (final e in singles.take(n)) _display(e.key)];
  }

  /// 지금 보여도 되는 문장만 남긴 색인.
  Map<String, List<int>> _openIndex([String part = '']) => {
        for (final e in _index.entries)
          if (e.key.contains(part))
            if (e.value.where((i) => _all[i].open).toList() case final l when l.isNotEmpty) e.key: l,
      };

  List<ChunkHit> search(String query) {
    final q = query.trim();
    if (q.isEmpty) return const [];
    // 한글 → 뜻·독음에서 찾는다.
    if (_hasHangul(q)) {
      final hits = [
        for (final s in _all)
          if ((s.ko.contains(q) || s.rd.contains(q)) && s.open) s,
      ];
      return hits.isEmpty ? const [] : [ChunkHit(q, hits, byMeaning: true)];
    }
    final nq = _norm(q);
    // 한국어 밖의 화면 언어는 화면에 보이는 뜻(번역)에서도 찾는다(12-26)
    final found = byMeaning([for (final s in _all) if (s.open) s], q);
    final meaning = [if (found.isNotEmpty) ChunkHit(q, found, byMeaning: true)];
    if (nq.isEmpty) return meaning;
    final open = _openIndex(nq);
    final keys = open.keys.toList()
      ..sort((a, b) {
        final ea = a == nq ? 0 : (a.startsWith(nq) ? 1 : 2);
        final eb = b == nq ? 0 : (b.startsWith(nq) ? 1 : 2);
        if (ea != eb) return ea.compareTo(eb);
        final c = open[b]!.length.compareTo(open[a]!.length);
        return c != 0 ? c : a.length.compareTo(b.length);
      });
    final chunks = [
      for (final k in keys.take(40))
        ChunkHit(_display(k), [for (final i in open[k]!) _all[i]]),
    ];
    // 폴란드어로 똑같이 있는 말이면 그것을 먼저, 아니면 뜻으로 찾은 것을 먼저
    return open.containsKey(nq) ? [chunks.first, ...meaning, ...chunks.skip(1)] : [...meaning, ...chunks];
  }

  /// 고른 화면 언어로 옮긴 뜻에 [query] 가 든 문장. 라틴 글자 한 자는 거의 모든 문장에 걸리므로 찾지 않는다.
  static List<IndexedSentence> byMeaning(List<IndexedSentence> all, String query) {
    final q = query.trim().toLowerCase();
    if (UiLang.code == 'ko' || q.isEmpty || RegExp(r'^[\x00-\u024F]$').hasMatch(q)) return const [];
    return [
      for (final s in all)
        if (UiLang.tr(s.ko).toLowerCase().contains(q)) s,
    ];
  }
}
