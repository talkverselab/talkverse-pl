import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/services/art_service.dart';
import 'package:polish_universe/services/content_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  List<int> cuts(int lines, int c) => [for (var i = 1; i <= lines; i++) ArtService.cutNo(i, lines, c)];

  test('회화 그림: 대사를 컷 수로 고르게 나눈다 — 그림이 대사보다 앞서지 않는다', () {
    expect(cuts(8, 4), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(cuts(10, 4), [1, 1, 1, 2, 2, 3, 3, 3, 4, 4]);
    expect(cuts(12, 4), [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4]);
    expect(cuts(14, 4), [1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4]);
    expect(cuts(12, 6), [for (var i = 1; i <= 12; i++) (i + 1) ~/ 2]);
  });

  test('회화 그림: 빠진 컷은 가장 가까운 컷, 그림이 없는 편은 null', () {
    SharedPreferences.setMockInitialValues({});
    ContentSync.instance.sceneIndex = {
      'e': {1: 'c1', 2: 'c2', 4: 'c4'},
    };
    String? at(int line) => ArtService.instance.sceneCut('e', line, total: 12)?.split('/').last;
    expect([at(1), at(4), at(12)], ['c1', 'c2', 'c4']);
    expect(at(7), anyOf('c2', 'c4'));
    expect(ArtService.instance.sceneCut('x', 1, total: 12), isNull);
  });
}
