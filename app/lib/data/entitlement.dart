import 'package:flutter/material.dart';

import 'account.dart';
import 'purchase.dart';
import '../screens/paywall_screen.dart';

/// 무료/유료 구분(2026-11-02, Talkverse ID·평생 이용권 연동 — 한자앱 entitlement 를 옮김).
/// 무료 = 회화 앞 [freeEpisodes]편 + 단어·표현·빈도 단어·문법·카드 전부. 유료 = 그 뒤 회화(앞으로 추가될 R2~R4 포함).
/// `premium` = Talkverse 계정 이용권(lang 'pl', auth.talkverse.uk) OR 이 기기에서 산·복원한 평생 이용권(스토어).
/// 경계는 사용자 확인 전 임시값 — 바꾸려면 [freeEpisodes] 만 고친다.
class Entitlement {
  Entitlement._();
  static const lang = 'pl';
  static const iosProduct = 'com.talkverse.pl.lifetime';
  static const androidProduct = 'lang_pl';
  /// 스토어 가격을 못 받았을 때 보여 주는 참고가(원).
  static const lifetimePriceKrw = 14900;
  static const freeEpisodes = 3;

  static bool get premium => Account.has(lang) || Purchase.owns(lang);

  /// 회화 편이 잠겼는가 — 편 번호(1부터)가 무료 범위를 넘으면 잠금.
  static bool episodeLocked(int index1) => !premium && index1 > freeEpisodes;

  static Future<void> showPaywall(BuildContext context) => PaywallScreen.show(context);
}
