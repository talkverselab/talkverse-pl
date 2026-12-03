import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/dialogue_service.dart';
import '../services/tts_service.dart';
import '../services/word_lookup.dart';

/// 회화 앞의 「새 단어」 — 이 편에 나오는 새 낱말을 한 칸씩 보여 주고 소리를 자동으로 들려준다(끄기·건너뛰기 가능).
/// 베트남어앱 `episode_word_intro.dart` 를 옮김(12-03). 새 낱말 = 편 원고의 lemmas(L1 이상 내용어, tools/episode_lemmas_pl.py)
/// 가운데 단어장에 뜻이 있는 것. 낱말이 없으면 바로 회화로 넘어간다.
class EpisodeWordIntro extends StatefulWidget {
  final Dialogue dialogue;
  final VoidCallback onDone;
  const EpisodeWordIntro({super.key, required this.dialogue, required this.onDone});

  static const _soundKey = 'word_intro_sound';

  /// 이 편의 새 낱말(나오는 차례, 겹침 없이) — (기본형, 뜻).
  static Future<List<(String, String)>> wordsOf(Dialogue d) async {
    final seen = <String>{};
    final bases = [for (final t in d.turns) for (final l in t.lemmas) if (seen.add(l.base.toLowerCase())) l.base.toLowerCase()];
    if (bases.isEmpty) return const [];
    final found = await WordLookup.byLemmas(bases);
    return [for (final b in bases) if ((found[b]?.meaningKo ?? '').isNotEmpty) (b, found[b]!.meaningKo!)];
  }

  @override
  State<EpisodeWordIntro> createState() => _EpisodeWordIntroState();
}

class _EpisodeWordIntroState extends State<EpisodeWordIntro> {
  List<(String, String)>? _words;
  final _page = PageController();
  int _i = 0;
  bool _sound = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await Prefs.getInstance();
    final words = await EpisodeWordIntro.wordsOf(widget.dialogue);
    if (!mounted) return;
    if (words.isEmpty) {
      widget.onDone();
      return;
    }
    setState(() {
      _sound = p.getBool(EpisodeWordIntro._soundKey) ?? true;
      _words = words;
    });
    _say(0);
  }

  void _say(int i) {
    final w = _words;
    if (_sound && w != null && i < w.length) TtsService.instance.speak(w[i].$1).catchError((_) {});
  }

  Future<void> _toggleSound() async {
    setState(() => _sound = !_sound);
    (await Prefs.getInstance()).setBool(EpisodeWordIntro._soundKey, _sound);
    if (_sound) {
      _say(_i);
    } else {
      TtsService.instance.stop().catchError((_) {});
    }
  }

  void _next() {
    if (_i >= _words!.length - 1) {
      _finish();
    } else {
      _page.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    }
  }

  void _finish() {
    TtsService.instance.stop().catchError((_) {});
    widget.onDone();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = _words;
    if (words == null) return const Center(child: CircularProgressIndicator(color: AppColors.beni));
    final last = _i >= words.length - 1;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 10, 0),
        child: Row(children: [
          Text('${tr('새 단어')} ${_i + 1} / ${words.length}',
              key: const ValueKey('word-intro-count'), style: const TextStyle(color: AppColors.sumi, fontSize: 14, fontWeight: FontWeight.w800)),
          const Spacer(),
          IconButton(
            key: const ValueKey('word-intro-sound'),
            tooltip: _sound ? tr('소리 끄기') : tr('소리 켜기'),
            onPressed: _toggleSound,
            icon: Icon(_sound ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: _sound ? AppColors.beni : AppColors.muted),
          ),
          TextButton(
            key: const ValueKey('word-intro-skip'),
            onPressed: _finish,
            child: Text(tr('건너뛰기'), style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 2, 18, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(value: (_i + 1) / words.length, minHeight: 5, backgroundColor: AppColors.line, color: AppColors.lusa),
        ),
      ),
      Expanded(
        child: PageView.builder(
          controller: _page,
          itemCount: words.length,
          onPageChanged: (i) {
            setState(() => _i = i);
            _say(i);
          },
          itemBuilder: (context, i) => _WordCard(words[i], onTap: () => TtsService.instance.speak(words[i].$1).catchError((_) {})),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 16 + bottomInset(context)),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            key: const ValueKey('word-intro-next'),
            onPressed: _next,
            style: FilledButton.styleFrom(backgroundColor: AppColors.sumi, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text(last ? tr('회화 시작') : tr('다음'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    ]);
  }
}

class _WordCard extends StatelessWidget {
  final (String, String) w;
  final VoidCallback onTap;
  const _WordCard(this.w, {required this.onTap});

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              decoration: BoxDecoration(color: AppColors.washi, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(16)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(w.$1, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.sumi, fontSize: 34, fontWeight: FontWeight.w800, height: 1.2)),
                const SizedBox(height: 12),
                Text(w.$2, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.sumiLight, fontSize: 18, fontWeight: FontWeight.w700, height: 1.35)),
                const SizedBox(height: 14),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.touch_app_rounded, size: 14, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Text(tr('누르면 다시 들려줘요'), style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
                ]),
              ]),
            ),
          ),
        ),
      );
}

/// 회화 재생 앞에 「새 단어」를 한 번 끼운다 — 다 보거나 건너뛰면 [child](회화)로.
class WithWordIntro extends StatefulWidget {
  final Dialogue dialogue;
  final Widget child;
  const WithWordIntro({super.key, required this.dialogue, required this.child});
  @override
  State<WithWordIntro> createState() => _WithWordIntroState();
}

class _WithWordIntroState extends State<WithWordIntro> {
  bool _intro = true;
  @override
  Widget build(BuildContext context) =>
      _intro ? EpisodeWordIntro(dialogue: widget.dialogue, onDone: () => setState(() => _intro = false)) : widget.child;
}
