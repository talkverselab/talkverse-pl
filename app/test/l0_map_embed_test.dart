import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/embed_env.dart' as env;
import 'package:polish_universe/widgets/l0_map.dart';

void main() {
  testWidgets('동네 지도 그림 경로: 통합 앱에서는 패키지 접두가 붙는다', (t) async {
    addTearDown(() => env.embedded = false);
    for (final (on, path) in [(false, 'assets/images/map/l0_town.jpg'), (true, 'packages/polish_universe/assets/images/map/l0_town.jpg')]) {
      env.embedded = on;
      await t.pumpWidget(MaterialApp(home: L0PlaceMap(key: ValueKey(on), places: const [], done: const {}, total: const {}, onTap: (_) {})));
      expect((t.widget<Image>(find.byType(Image)).image as AssetImage).assetName, path);
    }
  });
}
