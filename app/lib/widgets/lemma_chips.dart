import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/db/app_database.dart';
import '../services/dialogue_service.dart';
import '../services/word_lookup.dart';
import 'word_anatomy_sheet.dart';

/// 문장의 내용어(레마) 칩 — 단어장에 있는 말은 뜻을 붙이고, 누르면 「낱말 해부」 시트(사전형 = 이 레마).
/// 단어장에 없는 말은 회색(누르면 시트는 열리되 뜻 없음). 없는 레마 목록은 uk 세션이 채운다(data/review/write/missing_lemmas.csv).
/// 일본어앱 `lemma_chips.dart` 를 옮김(사용자 지시 2026-11-04).
class LemmaChips extends StatelessWidget {
  final DialogueTurn turn;
  final bool compact;
  const LemmaChips({super.key, required this.turn, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final seen = <String>{};
    final lemmas = [for (final l in turn.lemmas) if (seen.add(l.base)) l];
    if (lemmas.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<Map<String, WordRow>>(
      key: ValueKey('${turn.num}:${turn.tl}'),
      future: WordLookup.byLemmas(lemmas.map((l) => l.base)),
      builder: (context, snap) {
        final found = snap.data ?? const {};
        return Wrap(spacing: 6, runSpacing: 6, children: [
          for (final l in lemmas)
            _Chip(
              label: l.base,
              gloss: WordLookup.shortGloss(found[l.base.toLowerCase()]),
              compact: compact,
              on: found[l.base.toLowerCase()] != null,
              onTap: () => WordAnatomySheet.show(context, l.surface.toLowerCase(), lemma: l.base, meaning: WordLookup.gloss(found[l.base.toLowerCase()])),
            ),
          if (snap.connectionState == ConnectionState.done && found.isEmpty)
            Padding(padding: const EdgeInsets.only(top: 2), child: Text(tr('단어장에 없는 말'), style: const TextStyle(fontSize: 10, color: AppColors.muted))),
        ]);
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String? gloss;
  final bool compact, on;
  final VoidCallback onTap;
  const _Chip({required this.label, this.gloss, this.compact = false, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 9, vertical: compact ? 3 : 4),
          decoration: BoxDecoration(
            color: on ? AppColors.washi : AppColors.washiDeep,
            border: Border.all(color: on ? AppColors.beni.withValues(alpha: 0.7) : AppColors.line),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: TextStyle(fontSize: compact ? 12 : 13.5, fontWeight: FontWeight.w800, color: on ? AppColors.sumi : AppColors.muted)),
            if (gloss != null && gloss!.isNotEmpty) ...[
              const SizedBox(width: 5),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(gloss!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: compact ? 10 : 11, color: AppColors.sumiLight)),
              ),
            ],
          ]),
        ),
      );
}
