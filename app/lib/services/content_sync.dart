import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import '../core/prefs.dart';
import 'learner_prefs.dart';
import '../core/embed_env.dart';

/// 그림(장면 컷·단어 그림) 기기 내려받기 + 버전 관리 — 사용자 지시 2026-11-04
/// "앱 시작할 때 로딩하면서 다운로드 받고, 업데이트 번호가 다르면 갱신".
///
/// - 시작 때 매니페스트 둘(단어 그림 `/art/pl/manifest`, 장면 컷 `/art/pl/scene/manifest`)을 받아
///   기기에 맞는 크기(폰 584·512, 태블릿 1168·512)의 파일 목록을 만들고, 그 목록의 `?v=` 해시로 **그림 버전**을 계산한다.
/// - 저장된 버전과 다르면(처음 설치 포함) 로딩 화면(`SyncScreen`)에서 바뀐 파일만 내려받는다(같은 `?v=` 는 건너뜀).
///   「나중에」를 누르면 앱을 먼저 열고 뒤에서 계속 받는다 — 아직 없는 그림은 네트워크로 바로 보인다.
/// - 파일은 앱 지원 폴더 `art/<키>` 에 두고, 색인 `art/index.json`(키 → v) 으로 관리한다.
/// - 그림을 그리는 쪽은 `artProvider(url)` 로 — 기기에 있으면 파일, 없으면 네트워크.
/// - 회화·단어 DB 버전은 번들 `assets/data/version.json` 의 `db` 번호(SeedLoader 가 비교).
class SyncProgress {
  final String phase; // idle | manifest | download | done | offline
  final int done, total;
  final bool running;
  const SyncProgress(this.phase, this.done, this.total, this.running);
  double get ratio => total == 0 ? 0 : done / total;
}

class ContentSync {
  ContentSync._();
  static final ContentSync instance = ContentSync._();

  static const wordsManifestUrl = 'https://auth.talkverse.uk/art/pl/manifest';
  static const sceneManifestUrl = 'https://auth.talkverse.uk/art/pl/scene/manifest';
  static const audioManifestUrl = 'https://auth.talkverse.uk/art/pl/audio/manifest';
  static const _prefVersion = 'art_version_v1';
  static const _prefLater = 'art_later_v1'; // 「나중에」를 고른 그림 버전 — 같은 버전이면 켤 때 다시 묻지 않는다
  static const _prefScene = 'art_scene_manifest_v1';
  static const _concurrency = 6;

  final ValueNotifier<SyncProgress> progress = ValueNotifier(const SyncProgress('idle', 0, 0, false));
  Directory? _dir;
  final Map<String, String> _index = {}; // 키(?v 뺀 것) → v
  final Map<String, String> _wanted = {}; // 키 → v (이번 버전 목록)
  String _base = 'https://auth.talkverse.uk/art';
  String? _wantedVersion;
  bool _large = false;
  bool _female = false; // 소리는 학습자 성별판만 미리 받는다(다른 판은 들을 때 주소로)
  bool _cancel = false;
  Map<String, Map<int, String>> sceneIndex = {}; // 편id → {컷 → 키(?v 포함)} — ArtService 가 네트워크 전에 본다
  String get base => _base;

  /// 시작 때 한 번. 색인을 읽고 매니페스트를 받아 "받을 게 있는지"를 돌려준다(오프라인이면 false).
  Future<bool> init({bool large = false, bool female = false}) async {
    _large = large;
    _female = female;
    try {
      _dir = Directory('${await dataDir()}/art');
      if (!await _dir!.exists()) await _dir!.create(recursive: true);
      final f = File('${_dir!.path}/index.json');
      if (await f.exists()) _index.addAll((json.decode(await f.readAsString()) as Map).cast<String, String>());
    } catch (e) {
      debugPrint('ContentSync: 색인 읽기 실패 $e');
    }
    final prefs = await Prefs.getInstance();
    // 저장된 장면 매니페스트가 있으면 먼저 색인으로(오프라인 대비)
    final cachedScene = prefs.getString(_prefScene);
    if (cachedScene != null) _applyScene(cachedScene);
    progress.value = const SyncProgress('manifest', 0, 0, true);
    final ok = await _fetchManifests(prefs);
    if (!ok) {
      progress.value = const SyncProgress('offline', 0, 0, false);
      return false;
    }
    final missing = _wanted.entries.where((e) => _index[e.key] != e.value).length;
    final stored = prefs.getString(_prefVersion);
    final need = missing > 0 && stored != _wantedVersion;
    progress.value = SyncProgress(need ? 'download' : 'done', _wanted.length - missing, _wanted.length, false);
    if (!need && stored != _wantedVersion) await prefs.setString(_prefVersion, _wantedVersion!);
    return need && prefs.getString(_prefLater) != _wantedVersion;
  }

  /// 그림 목록을 받아 두었는가(없으면 몇 장인지 모른다).
  bool get listed => _wantedVersion != null;

  /// 아직 받지 않은 그림 수.
  int get missing => _wanted.entries.where((e) => _index[e.key] != e.value).length;

  /// 설정 줄에 보일 「받은 수 / 전체」(목록이 없으면 …).
  String get summary => listed ? '${_wanted.length - missing} / ${_wanted.length}' : '…';

  /// 설정에서 열었는데 켤 때 목록을 못 받았으면 다시 받는다. 받았으면 true.
  Future<bool> ensureListed() async {
    if (!listed) await init(large: _large, female: LearnerPrefs.isFemale);
    return listed;
  }

  /// 「나중에」 — 받기를 멈추고, 이 버전은 켤 때 다시 묻지 않는다(설정에서 이어 받는다).
  Future<void> later() async {
    cancel();
    final v = _wantedVersion;
    if (v != null) await (await Prefs.getInstance()).setString(_prefLater, v);
  }

  Future<bool> _fetchManifests(Prefs prefs) async {
    try {
      // 둘을 함께 받는다(차례로 받으면 그만큼 시작이 늦다)
      final scene = _get(sceneManifestUrl).then<String?>((v) => v, onError: (Object _) => null);
      final audio = _get(audioManifestUrl).then<String?>((v) => v, onError: (Object _) => null);
      final w = await _get(wordsManifestUrl);
      if (w == null) return false;
      // 장면 컷이 아직 없거나(폴란드어 0장) 장면 매니페스트만 실패하면 단어 그림만으로 진행
      final s = await scene ?? '{"items":[]}';
      final a = await audio; // 소리 목록만 실패해도 그림은 받는다
      _wanted.clear();
      final wj = json.decode(w) as Map<String, dynamic>;
      _base = (wj['base'] as String? ?? _base).replaceAll(RegExp(r'/$'), '');
      for (final it in (wj['items'] as List? ?? const [])) {
        final k = (it as Map)['key_512'] as String?;
        if (k != null) _put(k);
      }
      _applyScene(s);
      await prefs.setString(_prefScene, s);
      if (a != null) _applyAudio(a);
      final keys = _wanted.entries.map((e) => '${e.key}@${e.value}').toList()..sort();
      _wantedVersion = sha1.convert(utf8.encode(keys.join('\n'))).toString().substring(0, 16);
      return true;
    } catch (e) {
      debugPrint('ContentSync: 매니페스트 실패 $e');
      return false;
    }
  }

  void _applyScene(String body) {
    try {
      final sj = json.decode(body) as Map<String, dynamic>;
      _base = (sj['base'] as String? ?? _base).replaceAll(RegExp(r'/$'), '');
      final idx = <String, Map<int, String>>{};
      for (final it in (sj['items'] as List? ?? const [])) {
        final m = it as Map<String, dynamic>;
        final k = (_large ? m['key_1168'] : m['key_584']) as String? ?? m['key_1168'] as String?;
        final ep = m['episode'] as String?;
        final cut = m['cut'];
        if (k == null || ep == null || cut is! int) continue;
        idx.putIfAbsent(ep, () => {})[cut] = k;
        _put(k);
      }
      sceneIndex = idx;
    } catch (e) {
      debugPrint('ContentSync: 장면 매니페스트 해석 실패 $e');
    }
  }

  /// 녹음 목록 → 미리 받을 소리(학습자 성별판).
  void _applyAudio(String body) {
    try {
      for (final it in ((json.decode(body) as Map<String, dynamic>)['items'] as List? ?? const [])) {
        final k = (it as Map)['key'];
        if (k is String && it['voice'] == (_female ? 'f' : 'm')) _put(k);
      }
    } catch (e) {
      debugPrint('ContentSync: 소리 매니페스트 해석 실패 $e');
    }
  }

  void _put(String keyWithV) {
    final i = keyWithV.indexOf('?v=');
    final key = i < 0 ? keyWithV : keyWithV.substring(0, i);
    final v = i < 0 ? '0' : keyWithV.substring(i + 3);
    _wanted[key] = v;
  }

  /// 모자란 파일을 내려받는다(여러 번 불러도 한 번만 돈다). 끝나면 버전을 저장.
  Future<void>? _running;
  Future<void> download() async {
    final r = _running;
    if (r != null) {
      if (!_cancel) return r;
      final at = _stops;
      await r; // 멈추는 중이면 다 멈춘 뒤 새로 시작한다
      if (at != _stops) return; // 기다리는 사이에 또 멈췄다 — 시작하지 않는다
    }
    await (_running ??= _download().whenComplete(() => _running = null));
  }

  Future<void> _download() async {
    _cancel = false;
    final todo = _wanted.entries.where((e) => _index[e.key] != e.value).toList();
    var done = _wanted.length - todo.length;
    progress.value = SyncProgress('download', done, _wanted.length, true);
    final q = List.of(todo);
    var since = 0;
    Future<void> worker() async {
      while (q.isNotEmpty && !_cancel) {
        final e = q.removeAt(0);
        if (await _fetchFile(e.key, e.value)) {
          _index[e.key] = e.value;
          since++;
        }
        done++;
        progress.value = SyncProgress('download', done, _wanted.length, true);
        if (since >= 20) {
          since = 0;
          await _saveIndex();
        }
      }
    }
    await Future.wait([for (var i = 0; i < _concurrency; i++) worker()]);
    await _saveIndex();
    final left = _wanted.entries.where((e) => _index[e.key] != e.value).length;
    if (left == 0 && _wantedVersion != null) {
      (await Prefs.getInstance()).setString(_prefVersion, _wantedVersion!);
    }
    progress.value = SyncProgress(left == 0 ? 'done' : 'download', _wanted.length - left, _wanted.length, false);
  }

  int _stops = 0; // 멈춘 횟수 — 받기·멈춤을 빨리 번갈아 눌러도 마지막에 누른 대로
  void cancel() {
    _cancel = true;
    _stops++;
  }

  /// 기기에 받아 둔 파일 키 목록(확인용).
  List<String> localFiles() => _index.keys.toList();

  Future<bool> _fetchFile(String key, String v) async {
    try {
      final f = File('${_dir!.path}/$key');
      await f.parent.create(recursive: true);
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
      try {
        final req = await client.getUrl(Uri.parse('$_base/$key${v == '0' ? '' : '?v=$v'}'));
        req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-pl/0.1');
        final res = await req.close().timeout(const Duration(seconds: 40));
        if (res.statusCode != 200) return false;
        final tmp = File('${f.path}.part');
        final sink = tmp.openWrite();
        await res.pipe(sink);
        await tmp.rename(f.path);
        return true;
      } finally {
        client.close(force: true);
      }
    } catch (e) {
      debugPrint('ContentSync: 받기 실패 $key $e');
      return false;
    }
  }

  Future<void> _saveIndex() async {
    try {
      await File('${_dir!.path}/index.json').writeAsString(json.encode(_index), flush: true);
    } catch (_) {}
  }

  /// 그림 주소(또는 키) → 기기 파일이 있으면 FileImage, 없으면 NetworkImage.
  ImageProvider provider(String url) {
    final f = localFile(url);
    return f != null ? FileImage(f) : NetworkImage(url);
  }

  File? localFile(String url) {
    if (_dir == null) return null;
    var key = url;
    if (key.startsWith(_base)) key = key.substring(_base.length);
    final i = key.indexOf('?v=');
    final v = i < 0 ? '0' : key.substring(i + 3);
    if (i >= 0) key = key.substring(0, i);
    key = key.replaceFirst(RegExp(r'^/'), '');
    if (_index[key] != v) return null;
    final f = File('${_dir!.path}/$key');
    return f.existsSync() ? f : null;
  }

  Future<String?> _get(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-pl/0.1');
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;
      return await res.transform(utf8.decoder).join();
    } finally {
      client.close(force: true);
    }
  }

  /// 앞으로 받을 그림 수·소리 수·대략 크기(MB, 적어도 1) — 받기 전에 묻는 화면용.
  /// 장당 KB 는 서버 파일을 모두 잰 평균(2026-12-26): 낱말 822장 17.8 · 장면 컷 폰 35.2 · 태블릿 92.6. 소리는 40개를 재어 한 개 26(2026-12-27). 크게 바뀌면 다시 잴 것.
  (int, int, int) get estimate {
    final keys = [for (final e in _wanted.entries) if (_index[e.key] != e.value) e.key];
    final cuts = keys.where((k) => k.startsWith('scene/')).length;
    final sounds = keys.where((k) => k.startsWith('audio/')).length;
    final mb = (cuts * (_large ? 93 : 35) + (keys.length - cuts - sounds) * 18 + sounds * 26) / 1024;
    return (keys.length - sounds, sounds, keys.isEmpty ? 0 : mb.round().clamp(1, 9999));
  }
}

/// 그림 주소 → 기기 파일 우선 ImageProvider(모든 Image.network 자리에서 쓴다).
ImageProvider artProvider(String url) => ContentSync.instance.provider(url);
