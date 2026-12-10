import 'package:flutter/material.dart' hide Text;
import '../core/theme.dart';
import '../core/tr_text.dart';

/// 화면 언어 고르기 — 처음 켤 때 한 번([first]), 그 뒤에는 프로필 설정에서(사용자 지시 2026-12-03, 베트남어앱 방식).
/// 고르면 앱 전체가 새 언어로 다시 뜬다(embed.dart 가 UiLang.notifier 를 듣는다).
class UiLangSelectScreen extends StatefulWidget {
  final bool first;
  const UiLangSelectScreen({super.key, this.first = false});

  @override
  State<UiLangSelectScreen> createState() => _UiLangSelectScreenState();
}

class _UiLangSelectScreenState extends State<UiLangSelectScreen> {
  late String _pick = UiLang.chosen ? UiLang.code : UiLang.guess();
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    if (!widget.first) Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    await UiLang.set(_pick);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: widget.first ? null : AppBar(title: Text(UiLang.tr('화면 언어'))),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // 아직 언어를 모르므로 두 말로 적는다
            const Text('언어를 골라 주세요', style: TextStyle(color: AppColors.sumi, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text('Choose your language', style: TextStyle(color: AppColors.muted, fontSize: 15)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  for (final (code, name, _) in UiLang.langs)
                    Card(
                      elevation: 0,
                      color: code == _pick ? AppColors.sumi.withValues(alpha: 0.08) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: code == _pick ? AppColors.sumi : Colors.black12, width: code == _pick ? 2 : 1),
                      ),
                      child: ListTile(
                        key: ValueKey('ui-lang-$code'),
                        title: Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        trailing: code == _pick ? const Icon(Icons.check_circle_rounded, color: AppColors.sumi) : null,
                        onTap: () => setState(() => _pick = code),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  key: const ValueKey('ui-lang-ok'),
                  onPressed: _busy ? null : _confirm,
                  style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white),
                  child: Text(_busy ? '…' : 'OK · ${UiLang.nameOf(_pick)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
