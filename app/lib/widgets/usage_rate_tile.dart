import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/account.dart';
import '../services/usage.dart';
import 'legal_links.dart';

/// 「내 정보」의 열람률 한 칸 — 유료 화면 중 연 수/전체 + 환불 기준 한 줄(누르면 환불 규정).
/// 로그인하지 않았거나 서버가 답하지 않으면 아무것도 그리지 않는다.
class UsageRateTile extends StatefulWidget {
  const UsageRateTile({super.key});
  @override
  State<UsageRateTile> createState() => _UsageRateTileState();
}

class _UsageRateTileState extends State<UsageRateTile> {
  Future<({int viewed, int total, int cut})?> _f = Usage.summary();

  @override
  void initState() {
    super.initState();
    Account.user.addListener(_again);
  }

  @override
  void dispose() {
    Account.user.removeListener(_again);
    super.dispose();
  }

  void _again() => setState(() => _f = Usage.summary());

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _f,
        builder: (context, s) {
          final v = s.data;
          if (v == null || !Account.signedIn) return const SizedBox.shrink();
          final pct = (v.viewed * 100 / v.total).floor();
          return Material(
            type: MaterialType.transparency,
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined, color: AppColors.tintaLight),
              title: Text(trf('유료 화면 열람 {0}/{1} ({2}%)', [v.viewed, v.total, pct])),
              subtitle: Text('${trf('유료 화면의 {0}% 이상을 열람하면 환불되지 않습니다', [v.cut])} · ${tr('환불 규정')}', style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.open_in_new, size: 18, color: AppColors.tintaLight),
              onTap: () => Legal.open(Usage.refundUrl),
            ),
          );
        },
      );
}
