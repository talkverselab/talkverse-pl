import 'l10n_dict.dart';
import 'ui_lang.dart';

export 'ui_lang.dart';

/// 옛 사전(영어·일본어) — 번역 묶음(UiLang)에 없는 문장의 예비. 일본어 말고는 영어로 받친다.
Map<String, String>? _legacy() => switch (UiLang.code) {
      'ko' => null,
      'ja' => kDictJa,
      _ => kDictEn,
    };

/// UI 문구 — 고른 화면 언어의 번역 묶음에서 찾고, 없으면 옛 사전, 그래도 없으면 한국어 그대로.
String tr(String ko) {
  if (UiLang.code == 'ko') return ko;
  final v = UiLang.tr(ko);
  if (v != ko) return v;
  return _legacy()?[ko] ?? ko;
}

/// 보간 문구 — 템플릿의 `{0}`, `{1}`… 자리에 값을 채운다.
/// 예) trf('{0}단계 · 문장당 {1}초', [stage, sec])
String trf(String template, List<Object?> args) {
  var s = tr(template);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}

/// 계정·결제 화면 문구(한자앱에서 옮긴 ko/en 쌍) — 한국어면 ko, 번역 묶음에 있으면 그 번역, 없으면 en.
String tk(String ko, String en) {
  if (UiLang.code == 'ko') return ko;
  final v = UiLang.tr(ko);
  return v != ko ? v : en;
}
