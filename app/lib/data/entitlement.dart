import 'package:flutter/material.dart';

import 'account.dart';
import 'purchase.dart';
import '../services/curriculum_catalog.dart';
import '../services/dialogue_service.dart';
import '../screens/paywall_screen.dart';

/// 무료/유료 구분 — PAYWALL_SPEC(uk 11-23, 사용자 「1 2 모두 진행」).
/// 무료 = 회화 L0 전부 · L1 절반 · L2~L4 다섯 편씩(편 파일의 free, 12-03 전 언어 공통), 커리큘럼 1단계, 글자·발음·단어 기본, 문법 앞 [CurriculumCatalog.freeSteps] 스텝, 언어감각 앞 [CurriculumCatalog.freeSenseLevels] 급.
/// 유료 = 2단계 이상(커리큘럼·회화), 문법 그 뒤 스텝, 언어감각 그 뒤 급, (켜지면) 맞춤 회화. 경계 값은 커리큘럼 JSON(서버)이 준다.
/// `premium` = Talkverse 계정 이용권(lang 'pl') OR 이 기기에서 산·복원한 lang_pl_*·all_* (스토어).
/// 잠긴 곳은 숨기지 않고 자물쇠 → 결제 화면.
class Entitlement {
  Entitlement._();
  static const lang = 'pl';
  static const freeEpisodes = 3;
  static const lockEnabled = true;

  static bool get premium => Account.has(lang) || Purchase.owns(lang);
  static bool get _lock => lockEnabled && !premium;

  /// 옛 L1 회화 탭(7편, R1 수준 = 1단계)은 무료.
  static bool episodeLocked(int index1) => false;

  /// 회화 편 — 편 파일의 free 표시가 있으면 그대로(12-03: L0 전부 · L1 절반 · L2~L4 다섯 편씩), 없으면 L0(R0)만 무료.
  static bool dialogueLocked(String id, String region, [bool? free]) => _lock && !(free ?? region == 'R0');

  /// 회화 첫 화면 카드의 편 — 마지막으로 연 편이 지금 잠겨 있으면(이용권이 끝남 등) 첫 대사·그림이 보이지 않게 열린 편으로 바꾼다(12-29).
  static Dialogue? cardDialogue(String? lastId, List<Dialogue> all) {
    final open = all.where((d) => !dialogueLocked(d.id, d.region, d.free));
    return open.where((d) => d.id == lastId).firstOrNull ?? open.firstOrNull;
  }

  /// 커리큘럼 단계(n) — 단계 JSON 의 free.
  static bool stageLocked(int n) {
    if (!_lock) return false;
    for (final s in CurriculumCatalog.instance.stages) {
      if (s.n == n) return !s.free;
    }
    return n != 1;
  }

  /// 문법 스텝(0부터) · 언어감각 급(0부터).
  static bool stepLocked(int index0) => _lock && index0 >= CurriculumCatalog.instance.freeSteps;
  static bool senseLevelLocked(int index0) => _lock && index0 >= CurriculumCatalog.instance.freeSenseLevels;

  static Future<void> showPaywall(BuildContext context) => PaywallScreen.show(context);
}
