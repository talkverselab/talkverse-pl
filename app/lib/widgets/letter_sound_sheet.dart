import 'dart:async';

import '../core/embed_env.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/pl_phonetics.dart';
import '../services/tts_service.dart';
import 'vowel_compare_chart.dart';

/// 글자 탭 → 발음 상세 시트(일본어앱 kana_sound_sheet 와 같은 구성).
/// 열리면 1초 뒤 자동 재생(음절 → 예시 낱말), IPA·소리 나는 곳·모음 위치·조음 그림·한국어 비교, 다시 듣기.
Future<void> showLetterSoundSheet(BuildContext context, {required PlSound sound, required Color color}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.washi,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (_) => LetterSoundSheet(sound: sound, color: color),
  );
}

class LetterSoundSheet extends StatefulWidget {
  final PlSound sound;
  final Color color;
  const LetterSoundSheet({super.key, required this.sound, required this.color});

  @override
  State<LetterSoundSheet> createState() => _LetterSoundSheetState();
}

class _LetterSoundSheetState extends State<LetterSoundSheet> {
  Timer? _autoPlay;
  bool _showChart = false;

  void _play() => TtsService.instance.speak('${widget.sound.say}. ${widget.sound.example}.');

  @override
  void initState() {
    super.initState();
    _autoPlay = Timer(const Duration(seconds: 1), _play);
  }

  @override
  void dispose() {
    _autoPlay?.cancel();
    TtsService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sound;
    final color = widget.color;
    final vc = s.vowel ? plVowelChartOf(s.letter) : null;
    final upper = s.letter[0].toUpperCase() + s.letter.substring(1);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (context, scroll) => SafeArea(
        top: false,
        child: ListView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(20, 12, 20, 32 + bottomInset(context)),
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: AppColors.sumiLight.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text('$upper ${s.letter}',
                          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.washi)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('IPA [${s.ipa}]', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                      const SizedBox(height: 4),
                      Text('${s.example} · ${UiLang.trWord(s.exampleKo, s.example)}',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
                      if (UiLang.code == 'ko') Text(trf('한글 표기 {0}', [s.rd]), style: const TextStyle(fontSize: 12, color: AppColors.sumiLight)),
                    ],
                  ),
                ),
                IconButton(
                  iconSize: 44,
                  color: color,
                  tooltip: tr('다시 듣기'),
                  icon: const Icon(Icons.play_circle_fill),
                  onPressed: _play,
                ),
              ],
            ),
            const SizedBox(height: 20),
            _section(tr('👄 소리나는 곳 · 입모양'), s.place, color),
            if (vc != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.washiDeep,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(UiLang.code == 'ko' ? tr('📍 모음 위치 — 폴란드어 vs 한국어') : tr('📍 모음 위치'),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
                    const SizedBox(height: 10),
                    VowelCompareChart(data: vc),
                  ],
                ),
              ),
            ],
            if (!s.vowel) ...[
              const SizedBox(height: 6),
              InkWell(
                onTap: () => setState(() => _showChart = !_showChart),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(_showChart ? Icons.expand_less : Icons.expand_more, size: 18, color: color),
                      Text(tr('자음 조음 위치 그림 보기'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
                    ],
                  ),
                ),
              ),
              // 임시 그림 — 출시 전 공용 그림으로 바꾼다(출처 표기 넣지 않음, 사용자 지시 2026-11-08)
              if (_showChart)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(assetPath('assets/images/ipa/places_of_articulation.png'), fit: BoxFit.contain),
                  ),
                ),
            ],
            const SizedBox(height: 14),
            if (UiLang.code == 'ko') _section(tr('🇰🇷 한국어와 비교'), trf('비슷한 소리: {0}\n\n{1}', [s.korSim, s.korDiff]), color),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, String body, Color color) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.washiDeep,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(fontSize: 13.5, height: 1.55, color: AppColors.sumi)),
          ],
        ),
      );
}
