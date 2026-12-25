import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;

import '../core/embed_env.dart';
import '../core/prefs.dart';
import '../core/ui_lang.dart';
import 'gender_form.dart';
import 'learner_prefs.dart';
import 'script_sync.dart';

/// 회화 리더(일본어앱 시안 02 「만화책 읽기형」)용 회화 모델 — 2026-11-02, 일본어앱 `dialogue_service.dart` 를 옮김.
///
/// 2026-11-18 일본어앱 빌드 113·114 맞춤: 회화는 `assets/data/dialogues/R<레벨>/<주제>/<편id>.json`(150편)을 읽고,
/// 각 파일은 서버에서 받은 판이 있으면 그것([ScriptSync]). 옛 `L1.json` 7편은 더 읽지 않는다.
/// (옛 설명) 폴란드어앱 복제(2026-11-02) — 지금 데이터는 `assets/data/dialogues/L1.json`(R1 7편, 편 메타 domain[]·scene) 하나뿐이라
/// 그것을 그대로 읽어 이 모양으로 바꾼다. 회화 콘텐츠는 바꾸지 않는다(사용자 지시 2026-11-02 "회화는 아직 하지마").
/// 칸: tl = 폴란드어(템플릿 칸 이름 `es`), gloss = 단어별 뜻(없음), rd = 한글 독음, ko = 한국어.
/// 문장 내용어 한 개: 표면형(문장 속)·기본형(사전형)·읽기(아직 비움) — 단어장 연결(사용자 지시 2026-11-04).
class Lemma {
  final String surface, base, reading;
  const Lemma(this.surface, this.base, this.reading);
}

class DialogueTurn {
  final int num;
  final String speaker; // A·B
  final String tl;
  final String gloss;
  final String rd;
  final String ko;
  final String note;
  final List<String> tags;
  final String? art; // 장면 그림 URL(나중에 채움)
  final List<Lemma> lemmas; // 문장 내용어(저장소 밖 .local_tools/add_lemmas.py 가 채움)
  final String? tlF, rdF; // 학습자가 여자일 때의 판(원고 es_f·rd_f)
  final String? at; // 채팅 시각
  final String? stamp; // 채팅 스탬프
  final bool bubble; // 채팅 말풍선
  final String emotion; // 음성용 감정 열
  const DialogueTurn({
    required this.num,
    required this.speaker,
    required this.tl,
    required this.gloss,
    required this.rd,
    required this.ko,
    required this.note,
    required this.tags,
    this.art,
    this.lemmas = const [],
    this.tlF,
    this.rdF,
    this.at,
    this.stamp,
    this.bubble = false,
    this.emotion = '',
  });

  /// 새 원고(R0~R4 편 JSON) 한 줄. 여자판(es_f)이 있으면 성별 칩이 뜨도록 `gender_m` 태그를 붙인다.
  factory DialogueTurn.fromJson(Map<String, dynamic> j) {
    final tags = (j['tags'] as List?)?.map((e) => '$e').toList() ?? <String>[];
    final f = j['es_f'] as String?;
    if (f != null && f.isNotEmpty && !tags.contains('gender_m')) tags.add('gender_m');
    return DialogueTurn(
      num: j['num'] as int? ?? 0,
      speaker: j['speaker'] as String? ?? 'A',
      tl: (j['es'] ?? j['tl']) as String? ?? '',
      gloss: j['gloss'] as String? ?? '',
      rd: j['rd'] as String? ?? '',
      ko: j['ko'] as String? ?? '',
      note: j['note'] as String? ?? '',
      tags: tags,
      art: j['art'] as String?,
      lemmas: [for (final l in (j['lemmas'] as List? ?? const [])) if (l is List && l.length >= 2) Lemma('${l[0]}', '${l[1]}', l.length > 2 ? '${l[2]}' : '')],
      tlF: f,
      rdF: j['rd_f'] as String?,
      at: j['at'] as String?,
      stamp: j['stamp'] as String?,
      bubble: j['ui'] == 'bubble',
      emotion: j['emotion'] as String? ?? '',
    );
  }

  /// 학습자 성별에 맞는 본문·독음 — 원고에 여자판이 있으면 그것, 없으면 규칙 치환(-łem→-łam).
  String textFor(bool female) => female ? (tlF ?? GenderForm.pl(tl, female: true)) : tl;
  String rdFor(bool female) => female ? (rdF ?? GenderForm.rd(rd, female: true)) : rd;

  factory DialogueTurn.fromL1(Map<String, dynamic> j) => DialogueTurn(
        num: j['num'] as int? ?? 0,
        speaker: j['speaker'] as String? ?? 'A',
        tl: (j['es'] ?? j['tl']) as String? ?? '',
        gloss: j['gloss'] as String? ?? '',
        rd: j['rd'] as String? ?? '',
        ko: j['ko'] as String? ?? '',
        note: j['note'] as String? ?? '',
        tags: (j['tags'] as List?)?.cast<String>() ?? const [],
        art: j['art'] as String?,
        lemmas: [for (final l in (j['lemmas'] as List? ?? const [])) if (l is List && l.length >= 2) Lemma('${l[0]}', '${l[1]}', l.length > 2 ? '${l[2]}' : '')],
      );

  /// 표면형 → 레마(캡션 낱말을 눌렀을 때 사전형 찾기).
  Lemma? lemmaOf(String surface) {
    final s = surface.toLowerCase();
    for (final l in lemmas) {
      if (l.surface.toLowerCase() == s) return l;
    }
    return null;
  }

  /// 그림 조회용 핵심 단어 후보: 폴란드어 문장의 낱말(긴 것부터).
  List<String> get pictureWords {
    final ws = tl.toLowerCase().split(RegExp(r"[^\p{L}'-]+", unicode: true)).where((w) => w.length >= 3).toSet().toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    return ws;
  }
}

class Dialogue {
  final String id;
  final String region; // 레벨 R0..R4
  final String island; // 주제
  final String title;
  final String emoji;
  final String scene;
  final Map<String, String> speakers;
  final Map<String, String> genders;
  final List<String> expressions;
  final List<DialogueTurn> turns;
  final String? art;
  final String kind; // survival short long chat
  final bool? free; // 이용권 없이 열림(편 파일의 free — 서버 원고로 바뀜). 없으면 단계로 판단
  /// 묶음 이름(편 파일의 `series`, 서버 원고로 바뀜) — 「토크버스 필수 회화」 편은 레벨 맨 위 줄에 ★필수 뱃지와 함께 보인다(ko 68c3d3e).
  final String series;
  bool get essential => series.isNotEmpty;
  const Dialogue({
    required this.id,
    required this.region,
    required this.island,
    required this.title,
    required this.emoji,
    required this.scene,
    required this.speakers,
    required this.genders,
    required this.expressions,
    required this.turns,
    this.art,
    this.kind = 'long',
    this.free,
    this.series = '',
  });

  /// 남자 이름·남자 직업(그 밖은 여자 목소리).
  static const _male = {'kuba', 'krzysztof', 'wojtek', 'jerzy', 'tomasz', 'marek', 'zbigniew', 'chłopiec', 'policjant', 'kontroler', 'gospodarz', 'dziadek', 'tata', 'pan'};

  factory Dialogue.fromJson(Map<String, dynamic> j) {
    final sp = ((j['speakers'] as Map?) ?? const {}).map((k, v) => MapEntry('$k', '$v'));
    return Dialogue(
      id: j['id'] as String,
      region: (j['level'] as String?) ?? 'R1',
      island: j['island'] as String? ?? 'life',
      kind: j['kind'] as String? ?? 'long',
      free: j['free'] is bool ? j['free'] as bool : null,
      title: j['title'] as String? ?? j['id'] as String,
      emoji: j['emoji'] as String? ?? '💬',
      scene: j['scene'] as String? ?? '',
      speakers: sp,
      genders: {for (final e in sp.entries) e.key: _male.contains(e.value.toLowerCase().split(' ').first) ? 'male' : 'female'},
      expressions: (j['expressions'] as List?)?.map((e) => '$e').toList() ?? const [],
      turns: ((j['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromJson(t as Map<String, dynamic>)).toList(),
      art: j['art'] as String?,
      series: j['series'] is String ? j['series'] as String : '',
    );
  }

  bool get isChat => kind == 'chat';

  /// 화면에 보일 턴 — 일본어앱 빌드 111(생성 음성 본문 우선). 폴란드어는 음성 색인이 아직 없어 원고 그대로.
  DialogueTurn view(DialogueTurn t) => t;

  /// 장면 설명의 「A」(학습자)를 이름(없으면 「나」)으로(일본어앱 빌드 111, 사용자 지시 2026-11-17).
  String get sceneShown {
    final named = LearnerPrefs.name.value.isNotEmpty;
    if (UiLang.code != 'ko') {
      // 번역은 「A」를 읽는 사람(you)으로 옮겨 둔다. `{name}` 자리는 이름, 없으면 영어 you·그 밖은 「나」의 번역.
      final t = UiLang.tr(scene);
      if (!t.contains('{name}')) return t;
      final who = named ? LearnerPrefs.name.value : (UiLang.code == 'en' ? 'you' : UiLang.tr('나'));
      final r = t.replaceAll('{name}', who);
      return t.startsWith('{name}') && who.isNotEmpty ? '${who[0].toUpperCase()}${who.substring(1)}${r.substring(who.length)}' : r;
    }
    return scene.replaceAllMapped(RegExp(r'(?<![A-Za-z])A(?![A-Za-z]) ?(가|의)?(?=[가-힣])'), (m) {
      final p = m[1] ?? '';
      if (named) return '${speakerName('A')}$p';
      return p == '가' ? '내가' : p == '의' ? '내' : '나';
    }).replaceAllMapped(RegExp(r'\{name\}(가|의)?'), (m) {
      final p = m[1] ?? '';
      if (named) return '${LearnerPrefs.name.value}$p';
      return p == '가' ? '내가' : p == '의' ? '내' : '나';
    });
  }

  /// 편 순서 키: survival → a → b → c, 번호 순.
  String get orderKey {
    final m = RegExp(r'_([abcs])(\d+)$').firstMatch(id);
    if (m == null) return id;
    const o = {'s': 0, 'a': 1, 'b': 2, 'c': 3};
    return '${o[m.group(1)]}${m.group(2)!.padLeft(2, '0')}';
  }

  /// 화자 표시 이름. `{name}` 자리는 학습자 이름(없으면 「나」).
  String speakerName(String sp) {
    final raw = speakers[sp] ?? sp;
    if (raw.contains('{name}')) return LearnerPrefs.name.value.isNotEmpty ? LearnerPrefs.name.value : UiLang.tr('나');
    return raw.replaceAll(RegExp(r'[{}]'), '');
  }

  /// 목소리 성별 — A 는 학습자(데이터상 남, 프로필 성별이 있으면 그쪽), B 카시아 = 여, C(직원·행인) = 데이터에 'any' 라 여.
  String voiceGender(String sp) {
    if (sp == 'A') return LearnerPrefs.voiceGender(sp);
    final g = genders[sp];
    return g == 'male' ? 'male' : 'female';
  }
}

class DialogueService {
  DialogueService._();
  static final DialogueService instance = DialogueService._();

  static const islands = ['survival', 'friends', 'love', 'life', 'travel', 'culture', 'work', 'study'];
  static const islandKo = {
    'survival': '서바이벌',
    'friends': '친구',
    'love': '사랑',
    'life': '생활',
    'travel': '여행',
    'culture': '문화',
    'work': '일',
    'study': '학업',
  };
  static const islandEmoji = {
    'survival': '🆘',
    'friends': '🤝',
    'love': '💘',
    'life': '🏠',
    'travel': '✈️',
    'culture': '🎬',
    'work': '💼',
    'study': '🎓',
  };
  static const levels = ['R0', 'R1', 'R2', 'R3', 'R4'];
  static const levelKo = {'R0': '왕초보', 'R1': '초보', 'R2': '중급', 'R3': '고급', 'R4': '최상급'};
  static const _prefLast = 'dialogue_last';

  final Map<String, Dialogue> _byId = {};
  Future<void>? _loading;
  String? _lastOpened;
  String? get lastOpenedId => _lastOpened;
  Future<void> setLastOpened(String id) async {
    _lastOpened = id;
    (await Prefs.getInstance()).setString(_prefLast, id);
  }

  /// 원고가 서버 판으로 바뀌어 다시 읽힐 때마다 오른다.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// 넓은 화면에서 탭이 동시에 떠 두 번 불려도 한 번만 읽는다.
  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    _lastOpened = (await Prefs.getInstance()).getString(_prefLast);
    await ScriptSync.instance.init();
    final before = ScriptSync.instance.rev;
    await _readAll();
    // 서버에 더 새 원고가 있으면 뒤에서 받아 다시 읽는다(없거나 실패하면 그대로)
    ScriptSync.instance.refresh().then((changed) async {
      if (!changed && ScriptSync.instance.rev == before) return; // 읽는 사이에 받기가 끝났을 수도 있다
      await _readAll();
      await UiLang.reload(); // 새 대사의 번역까지 읽은 뒤 화면에 알린다
      revision.value++;
    });
  }

  /// 앱 안 편 + 서버에서 받은 새 편. 각 파일은 덮어쓴 판이 있으면 그것.
  Future<void> _readAll() async {
    final sync = ScriptSync.instance;
    await sync.init();
    final pat = RegExp(r'^assets/data/dialogues/R[0-4]/[^/]+/[^/]+\.json$');
    final rels = <String>{};
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      rels.addAll(manifest.listAssets().map(stripAssetPrefix).where(pat.hasMatch).map((p) => p.substring('assets/data/'.length)));
    } catch (_) {}
    rels
      ..addAll(sync.added.where((p) => pat.hasMatch('assets/data/$p')))
      ..removeAll(sync.removed);
    final next = <String, Dialogue>{};
    for (final rel in rels) {
      try {
        final d = Dialogue.fromJson(json.decode(await sync.load(rel)) as Map<String, dynamic>);
        if (d.turns.isNotEmpty) next[d.id] = d;
      } catch (_) {}
    }
    _byId
      ..clear()
      ..addAll(next);
  }

  Dialogue? byId(String id) => _byId[id];
  List<Dialogue> get all {
    final out = _byId.values.toList()..sort((a, b) => '${a.region}${a.orderKey}'.compareTo('${b.region}${b.orderKey}'));
    return out;
  }

  List<String> get regions => levels.where((r) => _byId.values.any((d) => d.region == r)).toList();

  List<Dialogue> list({String? region, String? island}) {
    final out = _byId.values.where((d) => (region == null || d.region == region) && (island == null || d.island == island)).toList();
    out.sort((a, b) => a.orderKey.compareTo(b.orderKey));
    return out;
  }

  /// 「토크버스 필수 회화」 편 — 편 id 순. 편 id 를 코드에 두지 않고 서버 원고의 `series` 로만 고른다.
  List<Dialogue> essentials(String region) => _byId.values.where((d) => d.essential && d.region == region).toList()..sort((a, b) => a.id.compareTo(b.id));

  List<String> islandsOf(String region) {
    final has = _byId.values.where((d) => d.region == region).map((d) => d.island).toSet();
    return islands.where(has.contains).toList();
  }

  int count(String region) => _byId.values.where((d) => d.region == region).length;
}
