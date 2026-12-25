import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/art_service.dart';
import '../services/content_sync.dart';
import '../services/tts_service.dart';

/// 「낱말 해부」 시트(UX 시안 pl-01 §2-A) — 캡션의 낱말을 누르면 아래에서 올라온다.
/// 폴란드어 7격 칩 + 한국어 조사 대응. 낱말별 사전형·격 데이터는 콘텐츠 작업(사용자 지시 뒤)에서 채우므로,
/// 지금은 낱말·듣기·단어 그림·격 체계 안내만 보이고 「사전형·지금 격」 칸은 '준비 중'.
class WordAnatomySheet extends StatelessWidget {
  final String word;
  final String? lemma; // 사전형(문장 레마) — 있으면 「사전형」 칸에
  final String? meaning; // 단어장 뜻(있으면)
  const WordAnatomySheet({super.key, required this.word, this.lemma, this.meaning});

  static Future<void> show(BuildContext context, String word, {String? lemma, String? meaning}) => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        backgroundColor: AppColors.washi,
        isScrollControlled: true,
        builder: (_) => WordAnatomySheet(word: word, lemma: lemma, meaning: meaning),
      );

  /// 7격 — 폴란드어 이름 · 한국어 · 대응 조사.
  static const cases = <(String, String, String)>[
    ('Mianownik', '주격', '~이/가'),
    ('Dopełniacz', '소유격', '~의 · ~이 없다'),
    ('Celownik', '여격', '~에게'),
    ('Biernik', '대격', '~을/를'),
    ('Narzędnik', '조격', '~로 · ~와 함께'),
    ('Miejscownik', '처격', '~에서(전치사와)'),
    ('Wołacz', '호격', '~야! (부를 때)'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset(context)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(word, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.sumi))),
            IconButton(onPressed: () => TtsService.instance.speak(word), icon: const Icon(Icons.volume_up, color: AppColors.beni)),
          ]),
          const SizedBox(height: 6),
          // 심사 정리(2026-11-22): 데이터가 없는 칸은 숨김(사전형은 레마가 있을 때만, 「지금 격」은 격 데이터가 들어올 때까지 뺌)
          if (lemma != null) _row(tr('사전형'), meaning == null || meaning!.isEmpty ? '$lemma' : '$lemma · $meaning'),
          const SizedBox(height: 12),
          Text(tr('폴란드어 7격 — 한국어 조사로'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.muted)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final (pl, ko, josa) in cases)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: AppColors.washi, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(18)),
                child: Text('$pl · ${tr(ko)} ${tr(josa)}', style: const TextStyle(fontSize: 12, color: AppColors.sumi)),
              ),
          ]),
          const SizedBox(height: 14),
          FutureBuilder<MapEntry<String, String>?>(
            future: () async {
              // 그림 단어는 사전형으로 등록돼 있어 레마로 먼저 찾는다
              if (lemma != null) {
                final u = await ArtService.instance.urlFor(lemma!);
                if (u != null) return MapEntry(lemma!, u);
              }
              return ArtService.instance.urlInText(word);
            }(),
            builder: (context, s) {
              final url = s.data?.value;
              if (url == null) return const SizedBox.shrink();
              return ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(aspectRatio: 1.6, child: Image(image: artProvider(url), fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())),
              );
            },
          ),
        ]),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 64, child: Text(k, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.muted))),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 13.5, color: AppColors.sumiLight))),
        ]),
      );
}
