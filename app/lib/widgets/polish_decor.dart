import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';

/// 일본어앱 화면(회화 리더·그림 카드·성과)이 쓰는 장식 — 인도네시아어앱 복제본을 폴란드어용으로(2026-11-02).
/// 워드마크 그라데이션은 talkverse.uk 폴란드어 페이지 `--a #e0506a → --a2 #f1c4cc` 잉크판(`AppColors.wordmark`).

/// 워드마크 그라데이션 구분선(일본어앱 BrushDivider 와 같은 모양).
class BrushDivider extends StatelessWidget {
  final double height;
  const BrushDivider({super.key, this.height = 3});
  @override
  Widget build(BuildContext context) => Container(
        height: height,
        decoration: BoxDecoration(gradient: AppColors.wordmark, borderRadius: BorderRadius.circular(height)),
      );
}

/// 워드마크 그라데이션 글자.
class GradText extends StatelessWidget {
  final String text;
  final TextStyle style;
  const GradText(this.text, {super.key, required this.style});
  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) => AppColors.wordmark.createShader(Rect.fromLTWH(0, 0, r.width, r.height)),
        child: Text(text, style: style.copyWith(color: Colors.white)),
      );
}
