import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/data/db/app_database.dart';
import 'package:polish_universe/data/entitlement.dart';
import 'package:polish_universe/data/purchase.dart';
import 'package:polish_universe/embed.dart';
import 'package:polish_universe/services/chunk_index_service.dart';
import 'package:polish_universe/services/dialogue_service.dart';
import 'package:polish_universe/services/grammar_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 이용권 없이 유료 내용이 새지 않는지: 문장 찾기의 문법 예문, 회화 첫 화면 카드(12-29).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Purchase.owned.value = const {});

  test('문장 찾기: 잠긴 문법 스텝(3스텝부터)의 예문은 이용권이 있어야 나온다', () async {
    SharedPreferences.setMockInitialValues({});
    appDb = AppDatabase(NativeDatabase.memory());
    addTearDown(appDb.close);
    final old = GrammarContent.reader;
    addTearDown(() => GrammarContent.reader = old);
    GrammarContent.reader = (rel) async {
      final n = RegExp(r'lesson(\d+)\.json$').firstMatch(rel)?.group(1);
      if (n == null || int.parse(n) > 3) return null;
      return '{"lesson":$n,"title":"t$n","patterns":[{"examples":[{"tl":"zebra$n wspolne","rd":"","ko":"얼룩말$n"}]}]}';
    };
    final svc = ChunkIndexService.instance;
    await svc.ensureLoaded();
    Set<String> found(String q) => {for (final h in svc.search(q)) for (final s in h.sentences) s.tl};
    expect(found('얼룩말'), {'zebra1 wspolne', 'zebra2 wspolne'});
    expect(found('zebra3'), isEmpty);
    expect(found('wspolne'), {'zebra1 wspolne', 'zebra2 wspolne'});
    expect(svc.topWords(99), isNot(contains('zebra3')));
    Purchase.owned.value = const {'lang_pl_life': 0};
    expect(found('얼룩말'), hasLength(3));
    expect(found('zebra3'), {'zebra3 wspolne'});
  });

  test('회화 첫 화면 카드: 마지막으로 연 편이 잠겨 있으면 열린 편', () async {
    SharedPreferences.setMockInitialValues({});
    await DialogueService.instance.ensureLoaded();
    final all = DialogueService.instance.all.toList();
    bool locked(Dialogue d) => Entitlement.dialogueLocked(d.id, d.region, d.free);
    final paidId = all.firstWhere(locked).id, freeId = all.lastWhere((d) => !locked(d)).id;
    expect(locked(Entitlement.cardDialogue(paidId, all)!), isFalse);
    expect(Entitlement.cardDialogue(freeId, all)!.id, freeId);
    expect(Entitlement.cardDialogue(null, const []), isNull);
    Purchase.owned.value = const {'lang_pl_life': 0};
    expect(Entitlement.cardDialogue(paidId, all)!.id, paidId);
  });
}
