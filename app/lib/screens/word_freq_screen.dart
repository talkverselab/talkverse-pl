import 'dart:convert';

import '../core/embed_env.dart';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/art_service.dart';
import '../services/content_sync.dart';
import '../services/tts_service.dart';

/// 절벽 단어 — 빈도 1~3,000위를 절벽구간(R1~R5)별 **20어 단원**으로, 단어는 **네모 타일**로 보여 준다(사용자 지시 2026-11-07, 일본어앱과 같은 구조).
/// 「회화 단어 포함」이면 회화에 나오지만 3,000위 밖인 단어(assets/data/freq/conv_words_pl.json)가 「회화」 구간으로 뒤에 붙는다.
/// 단어 DB 는 그대로 두고 화면에서만 합친다. 순위는 절벽 표의 순위라 이름·비속어를 뺀 자리는 건너뛴다.
class WordFreqScreen extends StatefulWidget {
  const WordFreqScreen({super.key});

  @override
  State<WordFreqScreen> createState() => _WordFreqScreenState();
}

const int kWordCap = 3000;
const int kUnit = 20;

/// 레마 절벽(누적 55/60/70/80% 첫 순위) — 앱 소개와 같은 값. R5 는 3,000위에서 끊는다.
const List<int> kWordCliffs = [136, 218, 594, 1939];

/// 화면 이름: 절벽 구간 R1~R5 → L0A·L0B·L1·L2·L3(사용자 12-01, 기준 vi 579c4b4). 내부 키는 R1~R5 그대로.
const kCliffNames = ['L0', 'L0', 'L1', 'L2', 'L3']; // 12-03: L0A·L0B 구분을 화면에서 없앰(vi 458595c) — 내부 키 R1·R2 는 그대로
String cliffLabel(String region) => region.startsWith('R') ? kCliffNames[int.parse(region.substring(1)) - 1] : region;

class _WordFreqScreenState extends State<WordFreqScreen> {
  List<WordEntry> _words = [];
  List<WordEntry> _conv = [];
  bool _loading = true;
  bool _withConv = false;
  String _filter = 'ALL';

  static Map<String, _Region> get _regions => {
        'ALL': _Region(tr('전체'), AppColors.sumi),
        'R1': _Region('${cliffLabel('R1')} · 1-${kWordCliffs[0]}', AppColors.beni),
        'R2': _Region('${cliffLabel('R2')} · ${kWordCliffs[0] + 1}-${kWordCliffs[1]}', AppColors.rojoLight),
        'R3': _Region('${cliffLabel('R3')} · ${kWordCliffs[1] + 1}-${kWordCliffs[2]}', AppColors.oliva),
        'R4': _Region('${cliffLabel('R4')} · ${kWordCliffs[2] + 1}-${kWordCliffs[3]}', AppColors.mar),
        'R5': _Region('${cliffLabel('R5')} · ${kWordCliffs[3] + 1}-$kWordCap', AppColors.muted),
        'C': _Region(tr('회화'), AppColors.lusa),
      };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString(assetPath('assets/data/freq/cliff_words_pl.csv'));
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(raw);
    final entries = <WordEntry>[];
    for (var i = 1; i < rows.length; i++) {
      final r = rows[i];
      if (r.length < 4) continue;
      if (kHiddenWords.contains('${r[1]}'.toLowerCase())) continue;
      entries.add(WordEntry(rank: int.tryParse('${r[0]}') ?? 0, word: '${r[1]}', ko: '${r[2]}', region: '${r[3]}'.trim()));
    }
    final conv = <WordEntry>[];
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/freq/conv_words_pl.json'))) as Map<String, dynamic>;
      var n = 0;
      for (final w in (j['words'] as List).cast<Map<String, dynamic>>()) {
        if (kHiddenWords.contains((w['word'] as String).toLowerCase())) continue;
        conv.add(WordEntry(rank: ++n, word: w['word'] as String, ko: (w['ko'] as String?) ?? '', region: 'C'));
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _words = entries;
      _conv = conv;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pool = _withConv ? [..._words, ..._conv] : _words;
    final filtered = _filter == 'ALL' ? pool : pool.where((w) => w.region == _filter).toList();
    final units = <List<WordEntry>>[
      for (var i = 0; i < filtered.length; i += kUnit) filtered.sublist(i, (i + kUnit).clamp(0, filtered.length)),
    ];
    final regions = _regions;
    final chips = regions.entries.where((e) => e.key != 'C' || _withConv).toList();

    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('절벽 단어'), style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(trf('빈도 {0}위 · {1}어 단원 · 탭하면 발음', ['3,000', kUnit]),
                style: const TextStyle(color: AppColors.sumiLight, fontSize: 10, letterSpacing: 1)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.beni))
          : Column(
              children: [
                Container(
                  color: AppColors.washiDeep,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _ModeButton(
                            label: tr('절벽구간 단어만'),
                            selected: !_withConv,
                            onTap: () => setState(() {
                              _withConv = false;
                              if (_filter == 'C') _filter = 'ALL';
                            }),
                          ),
                          const SizedBox(width: 8),
                          _ModeButton(label: trf('회화 단어 포함 (+{0})', [_conv.length]), selected: _withConv, onTap: () => setState(() => _withConv = true)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 32,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final e in chips)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () => setState(() => _filter = e.key),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _filter == e.key ? e.value.color : AppColors.washi,
                                      border: Border.all(color: e.value.color, width: _filter == e.key ? 1.5 : 0.8),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(e.value.label,
                                        style: TextStyle(color: _filter == e.key ? AppColors.washi : e.value.color, fontWeight: FontWeight.w700, fontSize: 12)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final cols = (c.maxWidth / 112).floor().clamp(3, 8); // 아이패드 오른쪽 칸에서도 칸 너비 기준
                      return ListView.builder(
                        padding: EdgeInsets.fromLTRB(12, 8, 12, 16 + bottomInset(context)),
                        itemCount: units.length,
                        itemBuilder: (context, i) => _UnitBlock(index: i + 1, words: units[i], regions: regions, cols: cols),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.sumi : AppColors.washi,
              border: Border.all(color: selected ? AppColors.sumi : AppColors.line),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(label, style: TextStyle(color: selected ? AppColors.washi : AppColors.sumi, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ),
      );
}

/// 한 단원 = 20어. 머리줄(단원 번호·순위 범위·구간) + 네모 타일 격자.
/// 12+ 기준(_uk_common 10번)으로 화면에서 빼는 낱말 — 취함·클럽·성적 낱말·비속어·마약, 거친 말·사람을 깎아내리는 말, 자살(12-26).
/// 「zostaw」부터 = 기본형 카드가 따로 있는 활용형과 같은 낱말의 다른 철자(사용자 「모두 고치기」 12-26). 회화에서 눌렀을 때의 뜻은 그대로 나온다.
@visibleForTesting
const kHiddenWords = {
  'pijany', 'klub', 'seks', 'seksowny', 'seksualny', 'cholera', 'narkotyk', 'tyłek', //
  'kurde', 'cholernie', 'szlag', 'idiota', 'palant', 'frajer', 'wariat', 'baba', 'samobójstwo', //
  'zostaw', 'idziesz', 'skarbie', 'chcecie', 'gdybyś', 'znalazłem', 'jezu', //
  'głupia', 'okay', 'pomóż', 'pokaż', 'zapomnij', 'słyszysz', //
  'spójrz', 'jesteście', 'zamknij', 'gdybym', 'spróbuj', 'poszło', 'uspokój', 'puść', //
  'dostaniesz', 'pójdziesz', 'pracujesz', 'wejdź', 'znajdziesz', 'boisz', 'znajdź', 'zostaniesz', //
  'niezła', 'chłopcze', 'ojcze', 'matko', 'zróbmy', 'chciałbyś', 'odejdź', 'idźcie', //
  'spójrzcie', 'najlepszą', 'wyjdź', 'zaufaj', 'przestańcie', 'przyszedłeś', 'myślicie', 'muszę', //
  'siostrę', 'żyję', 'przejmuj', 'jedziesz', 'zabij', 'opowiedz', 'obudź', 'były', //
  'szefie', 'siostro', 'faceta', 'rzuć', 'mil', 'beze', //
};

class _UnitBlock extends StatelessWidget {
  final int index, cols;
  final List<WordEntry> words;
  final Map<String, _Region> regions;
  const _UnitBlock({required this.index, required this.words, required this.regions, required this.cols});

  @override
  Widget build(BuildContext context) {
    final first = words.first;
    final last = words.last;
    final region = regions[first.region];
    final range = first.region == 'C' ? trf('회화 {0}-{1}', [first.rank, last.rank]) : '#${first.rank}-${last.rank}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 6, 2, 6),
            child: Row(
              children: [
                Text(trf('{0}단원', [index]), style: const TextStyle(color: AppColors.sumi, fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Text(range, style: const TextStyle(color: AppColors.sumiLight, fontSize: 11)),
                const Spacer(),
                if (region != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: region.color, borderRadius: BorderRadius.circular(2)),
                    child: Text(first.region == 'C' ? tr('회화') : cliffLabel(first.region),
                        style: const TextStyle(color: AppColors.washi, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 6, crossAxisSpacing: 6),
            itemCount: words.length,
            itemBuilder: (context, i) => _WordTile(w: words[i], color: region?.color ?? AppColors.sumi),
          ),
        ],
      ),
    );
  }
}

/// 네모 타일 — 순위 · 그림(있으면) · 단어 · 뜻. 탭하면 발음.
class _WordTile extends StatelessWidget {
  final WordEntry w;
  final Color color;
  const _WordTile({required this.w, required this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => TtsService.instance.speak(w.word),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.washi,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(w.region == 'C' ? tr('회화') : '#${w.rank}', style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 2),
            // 글자를 먼저 놓고 남는 높이만 그림에 준다 — 타일 크기가 어떻든 넘치지 않게.
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) => Center(child: _Thumb(word: w.word, size: c.biggest.shortestSide.clamp(1.0, 72.0))),
              ),
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(w.word, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
            ),
            if (w.ko.isNotEmpty)
              Text(UiLang.trWord(w.ko, w.word), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: AppColors.sumiLight)),
          ],
        ),
      ),
    );
  }
}

/// 그림이 있으면 그림, 없으면 자리만(타일 높이를 맞춘다).
class _Thumb extends StatelessWidget {
  final String word;
  final double size;
  const _Thumb({required this.word, required this.size});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: FutureBuilder<String?>(
          future: ArtService.instance.urlFor(word),
          builder: (context, s) => s.data == null
              ? Center(child: Text(word.characters.first.toUpperCase(), style: TextStyle(fontSize: size * 0.5, fontWeight: FontWeight.w800, color: AppColors.line)))
              : Image(image: artProvider(s.data!), fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
        ),
      );
}

class WordEntry {
  final int rank;
  final String word;
  final String ko;
  final String region; // R1~R5 · C(회화 단어)
  const WordEntry({required this.rank, required this.word, required this.ko, required this.region});
}

class _Region {
  final String label;
  final Color color;
  const _Region(this.label, this.color);
}
