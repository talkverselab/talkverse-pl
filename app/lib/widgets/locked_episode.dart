import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/entitlement.dart';

/// 잠긴 편을 열었을 때의 화면 — 본문 대신 자물쇠 안내와 「이용권 보기」(12-03, vi episode_screen 방식).
/// 목록에서만 막으면 정규과정 같은 다른 길로 들어와 열리므로, 편을 여는 화면마다 이것으로 막는다.
class LockedEpisodeScreen extends StatelessWidget {
  final String title;
  const LockedEpisodeScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        appBar: AppBar(title: Text(title, style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w800, fontSize: 15))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.lock_outline_rounded, size: 44, color: AppColors.muted),
              const SizedBox(height: 14),
              Text(tr('이 편은 이용권이 있어야 열립니다.'), key: const ValueKey('episode-locked'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi)),
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('episode-locked-paywall'),
                onPressed: () => Entitlement.showPaywall(context),
                style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white),
                child: Text(tr('이용권 보기')),
              ),
            ]),
          ),
        ),
      );
}
