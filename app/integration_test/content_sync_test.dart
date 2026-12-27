// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:polish_universe/services/content_sync.dart';

/// 실제 서버에서 그림 목록을 받고, 파일을 내려받아 기기 파일로 찾아지는지 확인(앱 시작 경로 ContentSync).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('그림 내려받기', (t) async {
    await t.runAsync(() async {
      final s = ContentSync.instance;
      final need = await s.init(large: true);
      final (n, sounds, mb) = s.estimate;
      print('SYNC need=$need files=$n sounds=$sounds mb=$mb base=${s.base} phase=${s.progress.value.phase}');
      expect(n, greaterThan(500)); // 단어 항목 1,500여 개가 그림 560여 장을 함께 쓴다
      final run = s.download();
      while (s.progress.value.done < 30 && s.progress.value.running) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      s.cancel();
      await run;
      final p = s.progress.value;
      print('SYNC after done=${p.done}/${p.total} phase=${p.phase}');
      expect(p.done, greaterThanOrEqualTo(30));
      final saved = s.localFiles();
      print('SYNC saved=${saved.length} first=${saved.isEmpty ? '-' : saved.first}');
      expect(saved, isNotEmpty);
      final f = s.localFile('${s.base}/${saved.first}');
      expect(f, isNotNull);
      print('SYNC file bytes=${f!.lengthSync()}');
      expect(f.lengthSync(), greaterThan(1000));
    });
  });
}
