import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:http/http.dart' as http;

import '../core/prefs.dart';
import 'content_sync.dart';
import 'learner_prefs.dart';

/// 서버에 올린 녹음(생성 음성 mp4) — 목록 `/art/pl/audio/manifest` 를 받아 **글자로** 찾는다.
/// 녹음의 문장이 지금 화면의 문장과 같을 때만 쓰므로, 본문이 바뀐 줄은 저절로 기기 음성으로 돌아간다.
/// 서버에 음성을 올리면 앱이 목록을 받아 새 빌드 없이 쓴다. 녹음이 없거나 재생에 실패하면 false → 부르는 쪽(TtsService)이 기기 음성으로.
class RecordedAudio {
  RecordedAudio._();
  static final RecordedAudio instance = RecordedAudio._();

  static const manifestUrl = 'https://auth.talkverse.uk/art/pl/audio/manifest';
  static const _pref = 'art_audio_manifest_v1';

  Map<String, Map<String, (String, int)>> _byText = const {}; // 글자(다듬은 것) → 판(m·f) → (주소, 길이 ms)
  AudioPlayer? _player;
  Completer<void>? _wait;
  int _gen = 0;

  int get count => _byText.length;

  /// 대소문자·구두점·공백을 뺀 글자.
  static String norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '');

  /// 시작 때 한 번 — 저장해 둔 목록을 먼저 쓰고, 새 목록은 뒤에서 받는다(기다리지 않는다).
  Future<void> init() async {
    try {
      final p = await Prefs.getInstance();
      final cached = p.getString(_pref);
      if (cached != null) apply(cached);
      unawaited(_fetch(p));
    } catch (e) {
      debugPrint('RecordedAudio: 목록 읽기 실패 $e');
    }
  }

  Future<void> _fetch(Prefs p) async {
    try {
      final r = await http.get(Uri.parse(manifestUrl)).timeout(const Duration(seconds: 20));
      if (r.statusCode != 200) return;
      final body = utf8.decode(r.bodyBytes);
      if (apply(body)) await p.setString(_pref, body);
    } catch (_) {/* 끊겨 있으면 저장해 둔 목록으로 */}
  }

  @visibleForTesting
  bool apply(String body) {
    try {
      final j = json.decode(body) as Map<String, dynamic>;
      final base = (j['base'] as String? ?? 'https://auth.talkverse.uk/art/').replaceAll(RegExp(r'/$'), '');
      final out = <String, Map<String, (String, int)>>{};
      for (final it in (j['items'] as List? ?? const [])) {
        final m = it as Map<String, dynamic>;
        final k = m['key'], voice = m['voice'], text = m['text'];
        if (k is! String || voice is! String || text is! String) continue;
        final n = norm(text);
        if (n.isEmpty) continue;
        out.putIfAbsent(n, () => {})[voice] = ('$base/$k', (m['ms'] as num?)?.toInt() ?? 0);
      }
      _byText = out;
      return true;
    } catch (e) {
      debugPrint('RecordedAudio: 목록 해석 실패 $e');
      return false;
    }
  }

  /// 이 글의 녹음(주소, 길이). [voice] = 'm'·'f' — 그 판이 없으면 녹음이 없는 것으로 본다(목소리 성별이 바뀌면 안 된다).
  /// [voice] 가 없으면 학습자 성별 판 → 아무 판.
  /// [learner] 가 false(상대역)면 녹음의 두 판은 목소리가 아니라 학습자 성별에 따른 글의 판이다 — 그 글이 있는 판을 그대로 쓴다.
  (String, int)? find(String text, {String? voice, bool learner = true}) {
    final v = _byText[norm(text)];
    if (v == null) return null;
    if (voice != null) return v[voice] ?? (learner ? null : v.values.first);
    return v[LearnerPrefs.isFemale ? 'f' : 'm'] ?? v.values.first;
  }

  /// 끝까지 재생한다. 녹음이 없거나 실패하면 false.
  Future<bool> play(String text, {String? voice, bool learner = true, double rate = 1.0}) async {
    final hit = find(text, voice: voice, learner: learner);
    if (hit == null) return false;
    final my = ++_gen;
    try {
      final p = _player ??= AudioPlayer();
      await p.stop();
      final old = _wait;
      if (old != null && !old.isCompleted) old.complete();
      final done = _wait = Completer<void>();
      final sub = p.onPlayerComplete.listen((_) {
        if (!done.isCompleted) done.complete();
      });
      try {
        await p.setPlaybackRate(rate);
        final f = ContentSync.instance.localFile(hit.$1); // 미리 받아 둔 소리가 있으면 파일로(인터넷 없이도)
        await p.play(f != null ? DeviceFileSource(f.path) : UrlSource(hit.$1)).timeout(const Duration(seconds: 8));
        if (my != _gen) return true;
        await p.setPlaybackRate(rate); // 일부 기기는 재생을 시작한 뒤에야 속도가 먹는다
        await done.future.timeout(Duration(milliseconds: (hit.$2 / rate).round() + 5000), onTimeout: () {});
      } finally {
        await sub.cancel();
      }
      return true;
    } catch (e) {
      debugPrint('RecordedAudio: 재생 실패 $e');
      return false;
    }
  }

  Future<void> stop() async {
    _gen++;
    final w = _wait;
    if (w != null && !w.isCompleted) w.complete();
    try {
      await _player?.stop();
    } catch (_) {}
  }
}
