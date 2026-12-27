import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/achievements.dart';
import '../services/pl_phonetics.dart';
import '../services/tts_service.dart';
import '../widgets/letter_sound_sheet.dart';

const _groupColors = [AppColors.beni, AppColors.rojo, AppColors.oliva];

/// 문자와 발음 — 일본어앱 「50음도와 발음」과 같은 구조(사용자 지시 2026-11-08, 공통 프롬프터 §5-3).
/// 묶음 칩(모음·자음·이중 문자/연음) + 격자 + 한글 보조 표기 토글. 글자 탭 → 발음 시트(1초 뒤 자동 재생).
class AlphabetScreen extends StatefulWidget {
  const AlphabetScreen({super.key});

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen> {
  int _group = 0;
  bool _showRd = true;

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _groupColors[_group];
    final items = plSounds.where((s) => s.group == _group).toList();
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        backgroundColor: AppColors.washi,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('문자와 발음'), style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(tr('탭하면 발음·IPA 상세'), style: const TextStyle(color: AppColors.sumiLight, fontSize: 10, letterSpacing: 2)),
          ],
        ),
        actions: [
          if (UiLang.code == 'ko') IconButton(
            tooltip: tr('한글 보조 표기'),
            icon: Text('가', style: TextStyle(fontWeight: FontWeight.w900, color: _showRd ? AppColors.beni : AppColors.sumiLight)),
            onPressed: () => setState(() => _showRd = !_showRd),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.washiDeep,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(plGroupLabels.length, (i) {
                  final on = _group == i;
                  final c = _groupColors[i];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _group = i),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: on ? c : AppColors.washi,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c, width: on ? 1.5 : 0.8),
                        ),
                        child: Text(tr(plGroupLabels[i]),
                            style: TextStyle(color: on ? AppColors.washi : c, fontWeight: FontWeight.w800, fontSize: 12)),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final cols = (c.maxWidth / 96).floor().clamp(3, 8);
                return GridView.builder(
                  padding: EdgeInsets.fromLTRB(12, 12, 12, 40 + bottomInset(context)),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) => _Cell(sound: items[i], color: color, showRd: _showRd),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final PlSound sound;
  final Color color;
  final bool showRd;
  const _Cell({required this.sound, required this.color, required this.showRd});

  @override
  Widget build(BuildContext context) {
    final upper = sound.letter[0].toUpperCase() + sound.letter.substring(1);
    return InkWell(
      onTap: () {
        Achieve.mark('alpha', sound.letter); // 열어 본 칸 — 달성률
        showLetterSoundSheet(context, sound: sound, color: color);
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.washi,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.7)),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.12), blurRadius: 4, offset: const Offset(1, 2))],
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$upper${sound.letter.length == 1 ? ' ${sound.letter}' : ''}',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.sumi, height: 1.1)),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('[${sound.ipa}]', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
            ),
            // 한글 근사 표기는 한국어 화면에서만. 다른 화면은 번역된 표기(ah·oh)가 있을 때만 보인다
            if (showRd && (UiLang.code == 'ko' || UiLang.tr(sound.rd) != sound.rd))
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(sound.rd, style: const TextStyle(fontSize: 11, color: AppColors.sumiLight)),
              ),
          ],
        ),
      ),
    );
  }
}
