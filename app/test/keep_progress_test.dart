import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/core/prefs.dart';
import 'package:polish_universe/data/db/app_database.dart';
import 'package:polish_universe/data/db/seed_loader.dart';
import 'package:polish_universe/screens/l0_course_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 자료 번호가 올라 다시 채워도 학습 기록이 남는다(2026-12-26).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  late AppDatabase db;
  late Prefs prefs;

  setUp(() async {
    prefs = await Prefs.getInstance();
    await prefs.clear();
    db = AppDatabase(NativeDatabase.memory());
    await SeedLoader(db).seedIfNeeded();
  });
  tearDown(() => db.close());

  Future<List<TurnRow>> turns() => (db.select(db.turns)..orderBy([(t) => OrderingTerm(expression: t.id)])).get();

  test('배운 문장·즐겨찾기·복습 횟수와 말하기 단계가 같은 문장에 남고, 없어진 턴의 기록만 버린다', () async {
    final before = await turns();
    final a = before[3], b = before.last;
    final when = DateTime(2026, 12, 1, 9);
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(
        turnId: Value(a.id), learned: const Value(true), favorite: const Value(true), lastReviewed: Value(when), reviewCount: const Value(5)));
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(turnId: Value(b.id), reviewCount: const Value(2)));
    // 새 자료에는 없는 턴
    final gone = await db.into(db.turns).insert(TurnsCompanion.insert(level: 'L1', episodeId: const Value('gone'), num: 1, speaker: 'A', es: 'x'));
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(turnId: Value(gone), learned: const Value(true)));
    await prefs.setInt('speak_best_${a.id}', 3); // 옛 꼴
    await prefs.setInt('speak_best_999999', 2); // 턴이 없는 옛 기록

    await prefs.setInt('db_version', -1);
    await SeedLoader(db).seedIfNeeded();

    final after = await turns();
    expect(after.length, before.length);
    final a2 = after[3], b2 = after.last;
    expect(a2.es, a.es);
    expect(a2.id, isNot(a.id)); // id 는 새로 매겨졌다
    final p = {for (final x in await db.select(db.userProgress).get()) x.turnId: x};
    expect(p.keys.toSet(), {a2.id, b2.id});
    expect((p[a2.id]!.learned, p[a2.id]!.favorite, p[a2.id]!.reviewCount, p[a2.id]!.lastReviewed), (true, true, 5, when));
    expect((p[b2.id]!.learned, p[b2.id]!.reviewCount), (false, 2));
    expect(prefs.getInt(SeedLoader.speakBestKey(a2)), 3);
    expect(prefs.getKeys().where((k) => k.startsWith('speak_best_')).length, 1);
  });

  test('다시 채우다 실패하면 옛 자료와 기록이 그대로 있다', () async {
    final a = (await turns())[2];
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(turnId: Value(a.id), learned: const Value(true)));
    // 새 턴을 넣는 순간 실패하게 한다
    await db.customStatement("CREATE TRIGGER stop BEFORE INSERT ON turns BEGIN SELECT RAISE(ABORT, 'stop'); END");
    await prefs.setInt('db_version', -1);
    await expectLater(SeedLoader(db).seedIfNeeded(), throwsA(anything));
    expect((await turns())[2].id, a.id);
    expect((await db.select(db.userProgress).getSingle()).turnId, a.id);
    expect(prefs.getInt('db_version'), -1); // 다음에 켤 때 다시 한다

    await db.customStatement('DROP TRIGGER stop');
    await SeedLoader(db).seedIfNeeded();
    expect((await db.select(db.userProgress).getSingle()).turnId, (await turns())[2].id);
  });

  test('L0 본 묶음: 묶음이 앞에 끼워져도 같은 묶음에 남는다', () async {
    const items = [L0Item('1', 'x', '', ''), L0Item('2', 'y', '', ''), L0Item('3', 'z', '', '')];
    const a = L0Bundle('a', 'a', '', ['1']), b = L0Bundle('b', 'b', '', ['2']), n = L0Bundle('n', 'n', '', ['3']);
    addTearDown(() => L0Data.arrange(const [], const []));
    await prefs.setStringList('l0_days_v2', ['2']); // 옛 기록 = 두 번째 묶음(b)
    L0Data.arrange(items.sublist(0, 2), const [a, b]);
    await L0Progress.migrateIds(L0Data.bundles);
    expect(await L0Progress.seenDays(), {2});
    L0Data.arrange(items, const [n, a, b]);
    expect(await L0Progress.seenDays(), {3});
    await L0Progress.markDay(1);
    await L0Progress.migrateIds(L0Data.bundles); // 두 번째부터는 아무 일도 안 한다
    expect(await L0Progress.seenDays(), {1, 3});
  });
}
