/// 「나라면?」 성별 칩(UX 시안 pl-01 §2-B) — 학습자 성별로 어미가 바뀌는 턴(`tags: gender_m`)을 규칙 치환으로 여성판으로.
/// 데이터는 남성판 하나(콘텐츠는 바꾸지 않음): 과거형 -łem→-łam(나), -łeś→-łaś(너에게), 호칭 pan→pani. 독음도 같은 규칙(웸→왐, 웨시→와시).
class GenderForm {
  GenderForm._();
  static final _pl = <RegExp, String>{
    RegExp(r'łem\b'): 'łam',
    RegExp(r'łeś\b'): 'łaś',
    RegExp(r'\bpan\b'): 'pani',
  };
  static final _rd = <RegExp, String>{
    RegExp(r'웸(?=[\s.,!?…]|$)'): '왐',
    RegExp(r'웨시(?=[\s.,!?…]|$)'): '와시',
    RegExp(r'(?<=^|\s)판(?=[\s.,!?…]|$)'): '파니',
  };

  static bool applies(List<String> tags) => tags.contains('gender_m');

  static String pl(String s, {required bool female}) => female ? _apply(s, _pl) : s;
  static String rd(String s, {required bool female}) => female ? _apply(s, _rd) : s;

  static String _apply(String s, Map<RegExp, String> rules) {
    var o = s;
    rules.forEach((re, to) => o = o.replaceAll(re, to));
    return o;
  }

  /// 바뀌는 어미 위치(강조용) — 여성판 문자열에서 łam·łaś·pani.
  static final changed = RegExp(r'łam\b|łaś\b|\bpani\b');
}
