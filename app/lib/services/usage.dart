import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../data/account.dart';
import '../data/entitlement.dart';
import '../usage_log.dart';
import 'audio_service.dart';
import 'speech_service.dart';
import 'tts_service.dart';

/// 화면 열람 기록(~/talkverse/_shared/talkverse_usage/USAGE_LOG.md, 2026-11-28) — 학습 화면 한 단위를 열 때 한 줄. 기준 구현 vi.
/// 화면 ID 는 `tools/usage_catalog_pl.py` 가 내보내는 목록(tool/usage_catalog.json)과 글자까지 같아야 한다 — 여기를 고치면 그 도구도 함께.
///   회화 편 = 편 id(r1_love_c2) · 언어감각 = sense/<회 id> · 문법 = grammar/step<번호> · 자주 쓰는 문장 = l0/day<일차>
class Usage {
  Usage._();

  /// 서버가 기준을 안 줄 때만 쓰는 값(%) — 보통은 서버 rule.none_from.
  static const refundCutPct = 30;
  static const refundUrl = 'https://talkverse.uk/refund/';

  static final _dialogueRe = RegExp(r'^r\d_\w+$');
  static bool _on = false;

  /// 앱 시작 때 한 번. 실패해도 앱에는 영향이 없다.
  static Future<void> init() async {
    if (_on) return;
    _on = true;
    int? build;
    try {
      build = int.tryParse((await PackageInfo.fromPlatform()).buildNumber);
    } catch (_) {}
    UsageLog.init(lang: Entitlement.lang, token: () async => Account.signedIn ? await Account.accessToken() : null, appBuild: build);
    WidgetsBinding.instance.addObserver(_Flush());
  }

  /// 회화 한 편(맞춤 회화처럼 목록에 없는 편은 기록하지 않음).
  static void dialogue(String id) {
    if (_dialogueRe.hasMatch(id)) UsageLog.view(id);
  }

  static void sense(String lessonId) => UsageLog.view('sense/$lessonId');
  static void l0Day(int day) => UsageLog.view('l0/day$day');
  static void step(int number) => UsageLog.view('grammar/step$number');

  /// 서버 summary 응답 → 유료 화면 중 연 수·전체·환불 기준(%). 유료 화면이 없으면 null.
  static ({int viewed, int total, int cut})? parse(Map<String, dynamic> j) {
    var viewed = 0, total = 0;
    for (final t in (j['tiers'] as List? ?? const [])) {
      if (t is! Map || t['tier'] == 'free') continue;
      viewed += (t['viewed'] as num?)?.toInt() ?? 0;
      total += (t['total'] as num?)?.toInt() ?? 0;
    }
    if (total <= 0) return null;
    final rule = j['rule'];
    final cut = rule is Map ? rule['none_from'] : null; // 비율(0~1)
    return (viewed: viewed, total: total, cut: cut is num && cut > 0 && cut <= 1 ? (cut * 100).round() : refundCutPct);
  }

  /// 로그인했고 서버가 답할 때만. 못 받으면 null.
  static Future<({int viewed, int total, int cut})?> summary() async {
    try {
      if (!Account.signedIn) return null;
      final at = await Account.accessToken();
      if (at == null || at.isEmpty) return null;
      await UsageLog.flush();
      final r = await http
          .get(Uri.parse('${Account.base}/v1/usage/summary?lang=${Entitlement.lang}'), headers: {'Authorization': 'Bearer $at'})
          .timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return null;
      return parse(json.decode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

class _Flush with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      UsageLog.flush();
      // 앱이 뒤로 가면 소리·마이크를 멈춘다(외부 리뷰 12-13). 영상은 LessonVideo 가 스스로 멈춘다.
      TtsService.instance.stop().catchError((_) {});
      AudioService.instance.stop().catchError((_) {});
      SpeechService.instance.cancel().catchError((_) {});
    }
  }
}
