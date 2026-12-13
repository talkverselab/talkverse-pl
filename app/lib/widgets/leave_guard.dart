import 'package:flutter/material.dart' hide Text;

import '../core/l10n.dart';
import '../core/tr_text.dart';

/// 문제를 푸는 중에 뒤로 가기(제스처·단추)를 누르면 한 번 묻는다(외부 리뷰 12-13 — 진행 중 화면에 PopScope).
/// [active] 가 false 면(시작 전·결과 화면) 그냥 닫힌다.
class LeaveGuard extends StatelessWidget {
  final bool active;
  final Widget child;
  const LeaveGuard({super.key, required this.active, required this.child});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !active,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(tr('문제 풀기를 그만할까요?')),
              content: Text(tr('지금까지 푼 것은 저장되지 않습니다.')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('계속 풀기'))),
                TextButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('그만하기'))),
              ],
            ),
          );
          if (ok == true && context.mounted) Navigator.of(context).pop();
        },
        child: child,
      );
}
