import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../widgets/polish_decor.dart';

/// 그림(장면 컷·단어 그림) 내려받기 — 먼저 개수·크기를 보여 주고 「지금 받기 / 나중에」를 묻는다. 누르기 전에는 받지 않는다(사용자 지시 2026-12-25).
/// 「나중에」·「그만 받고 앱 열기」 = 정말 멈춘다. 이어 받기는 프로필 → 설정 → 「그림과 소리 내려받기」(그때는 [next] 없이 열고 닫는다).
class SyncScreen extends StatefulWidget {
  final Widget? next;
  const SyncScreen({super.key, this.next});

  /// 이번 실행에서 내려받기 화면을 지났는가 — 화면 언어를 고른 뒤 앱이 다시 그려질 때 또 뜨지 않게.
  static bool passed = false;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  final _sync = ContentSync.instance;
  bool _left = false;
  bool _started = false;
  bool _listing = false; // 설정에서 열었을 때 그림 목록을 받는 중
  int _failed = 0;
  late (int, int, int) _size = _sync.estimate; // 받는 동안 줄어들지 않게 시작할 때 값

  bool get _settings => widget.next == null;

  @override
  void initState() {
    super.initState();
    if (!_sync.listed) _list();
  }

  @override
  void dispose() {
    if (_started && !_left) _sync.cancel(); // 뒤로 가기로 나가도 뒤에서 몰래 받지 않는다
    super.dispose();
  }

  Future<void> _list() async {
    setState(() => _listing = true);
    await _sync.ensureListed();
    if (!mounted) return;
    setState(() {
      _listing = false;
      _size = _sync.estimate;
    });
  }

  void _start() {
    setState(() {
      _started = true;
      _failed = 0;
      _size = _sync.estimate;
    });
    _sync.download().then((_) {
      if (!mounted || _left) return;
      final left = _sync.missing;
      if (left > 0) {
        setState(() => _failed = left);
      } else {
        _go();
      }
    });
  }

  void _later() {
    _sync.later();
    _go();
  }

  void _go() {
    if (_left) return;
    _left = true;
    final next = widget.next;
    if (next == null) {
      Navigator.of(context).pop();
      return;
    }
    SyncScreen.passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => next,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  static const _body = TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5);

  Widget _primary(String t, VoidCallback f) => FilledButton(
        onPressed: f,
        style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()),
        child: Text(t, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  Widget _secondary(String t, VoidCallback f) => OutlinedButton(
        onPressed: f,
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line), shape: const StadiumBorder(), minimumSize: const Size.fromHeight(46)),
        child: Text(t, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  List<Widget> _ask() {
    final (n, sounds, mb) = _size;
    if (_listing) return const [Center(child: CircularProgressIndicator(color: AppColors.beni))];
    if (!_sync.listed) {
      return [
        Text(tr('네트워크에 연결하지 못했습니다. 와이파이·데이터를 확인해 주세요.'), textAlign: TextAlign.center, style: _body),
        const SizedBox(height: 22),
        _primary(tr('다시 받기'), _list),
        const SizedBox(height: 10),
        _secondary(tr(_settings ? '닫기' : '앱 열기'), _go),
      ];
    }
    return [
      Text(tr('미리 받아 두면 그림과 소리가 기다림 없이 바로 나와요.'), textAlign: TextAlign.center, style: _body),
      const SizedBox(height: 14),
      Text(trf('그림 {0}장 · 소리 {1}개 · 약 {2}MB', [n, sounds, mb]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
      const SizedBox(height: 6),
      Text(tr('와이파이에서 받기를 권해요.'), textAlign: TextAlign.center, style: _body),
      if (!_settings) ...[
        const SizedBox(height: 6),
        Text(tr('「나중에」를 고르면 받지 않고 앱을 엽니다. 프로필의 설정에서 언제든 받을 수 있어요.'), textAlign: TextAlign.center, style: _body),
      ],
      const SizedBox(height: 22),
      _primary(tr('지금 받기'), _start),
      const SizedBox(height: 10),
      _secondary(tr('나중에'), _later),
    ];
  }

  List<Widget> _progress(SyncProgress p) {
    final (n, sounds, mb) = _size;
    return [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.washiDeep, color: AppColors.beni),
      ),
      const SizedBox(height: 10),
      Text('${p.done} / ${p.total}   ·   ${trf('그림 {0}장 · 소리 {1}개 · 약 {2}MB', [n, sounds, mb])}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      const SizedBox(height: 28),
      if (_failed > 0) ...[
        Text(trf('{0}개를 받지 못했어요.', [_failed]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.beni)),
        const SizedBox(height: 10),
        _primary(tr('다시 받기'), _start),
        const SizedBox(height: 8),
      ],
      _secondary(tr(_settings ? '닫기' : (_failed > 0 ? '앱 열기' : '그만 받고 앱 열기')), _later),
    ];
  }

  /// 뒤로 가기 — 화면이 사라지는 움직임이 끝나길 기다리지 않고 바로 멈춘다(그사이 다시 열어 받기 시작한 것을 끊지 않게).
  void _popped(bool did, Object? _) {
    if (!did || _left) return;
    _left = true;
    if (_started) _sync.cancel();
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(onPopInvokedWithResult: _popped, child: _page(context));

  Widget _page(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ValueListenableBuilder<SyncProgress>(
                  valueListenable: _sync.progress,
                  builder: (context, p, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Center(child: GradText(tr('폴란드어유니버스'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
                    const SizedBox(height: 28),
                    Text(tr(_started && _failed == 0 ? '그림과 소리를 받는 중' : '그림과 소리 내려받기'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                    const SizedBox(height: 14),
                    ...(_started ? _progress(p) : _ask()),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}
