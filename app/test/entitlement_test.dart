import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/data/entitlement.dart';
import 'package:polish_universe/data/purchase.dart';
import 'package:polish_universe/services/curriculum_catalog.dart';

/// PAYWALL_SPEC 잠금 경계: 1단계 열림 · 2단계 잠김 · 이용권 있으면 열림.
void main() {
  setUp(() {
    final cat = CurriculumCatalog.instance..reset();
    final p = CurriculumCatalog.parse('{"rev":2,"freeSteps":2,"freeSenseLevels":1,"stages":[{"n":1,"free":true,"dialogueIds":["r0_a","r1_b"]},{"n":2,"free":false,"dialogueIds":["r2_c"]}]}')!;
    cat
      ..rev = p.$1
      ..stages = p.$2;
    Purchase.owned.value = const {};
  });
  tearDown(() {
    CurriculumCatalog.instance.reset();
    Purchase.owned.value = const {};
  });

  test('이용권 없음: 1단계 열림, 2단계 잠김, 문법 3스텝·언어감각 2급부터 잠김', () {
    expect(Entitlement.stageLocked(1), isFalse);
    expect(Entitlement.stageLocked(2), isTrue);
    expect(Entitlement.dialogueLocked('r1_b', 'R1'), isFalse);
    expect(Entitlement.dialogueLocked('r2_c', 'R2'), isTrue);
    expect(Entitlement.stepLocked(1), isFalse);
    expect(Entitlement.stepLocked(2), isTrue);
    expect(Entitlement.senseLevelLocked(0), isFalse);
    expect(Entitlement.senseLevelLocked(1), isTrue);
  });

  test('언어 이용권(lang_pl_1y) 또는 종합(all_life)이 있으면 전부 열림, 기한 지나면 다시 잠김', () {
    final later = DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch;
    Purchase.owned.value = {'lang_pl_1y': later};
    expect(Entitlement.stageLocked(2), isFalse);
    expect(Entitlement.dialogueLocked('r2_c', 'R2'), isFalse);
    expect(Entitlement.stepLocked(5), isFalse);
    Purchase.owned.value = {'all_life': 0};
    expect(Entitlement.senseLevelLocked(5), isFalse);
    Purchase.owned.value = {'lang_pl_1m': DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch};
    expect(Entitlement.stageLocked(2), isTrue);
    Purchase.owned.value = {'lang_hu_life': 0}; // 다른 언어 이용권은 안 열림
    expect(Entitlement.stageLocked(2), isTrue);
  });

  test('JSON 값이 없으면 기본(1단계만 무료·스텝 2·급 1), 단계 JSON 이 없으면 R0·R1 무료', () {
    final p = CurriculumCatalog.parse('{"rev":1,"stages":[{"n":1,"dialogueIds":["a"]},{"n":3,"dialogueIds":["b"]}]}')!;
    expect(p.$2.first.free, isTrue);
    expect(p.$2.last.free, isFalse);
    CurriculumCatalog.instance.reset();
    expect(Entitlement.dialogueLocked('x', 'R1'), isFalse);
    expect(Entitlement.dialogueLocked('y', 'R3'), isTrue);
    expect(Purchase.mergeExpiry(null, 5), 5);
    expect(Purchase.mergeExpiry(0, 5), 0);
    expect(Purchase.mergeExpiry(7, 5), 7);
  });
}
