import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class StepRecords extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get steps => integer()();

  DateTimeColumn get date => dateTime()();

  BoolColumn get synced =>
      boolean().withDefault(
        const Constant(false),
      )();

  TextColumn get type =>
      text().withDefault(
        const Constant('live'),
      )();

  TextColumn get userId =>
      text()();
}

@DriftDatabase(tables: [StepRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  /// Migrate v1 → v2: add `type` and `userId` columns
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // m.addColumn() requires GeneratedColumn which isn't directly
            // accessible from the table DSL — raw SQL is the reliable approach.
            await customStatement(
              "ALTER TABLE step_records ADD COLUMN type TEXT NOT NULL DEFAULT 'live'",
            );
            await customStatement(
              "ALTER TABLE step_records ADD COLUMN user_id TEXT NOT NULL DEFAULT ''",
            );
          }
        },
      );

  // =========================
  // INSERT
  // =========================

  Future<int> insertStep(StepRecordsCompanion step) {
    return into(stepRecords).insert(step);
  }

  // =========================
  // WATCH — filtered by userId
  // =========================

  Stream<List<StepRecord>> watchAllSteps({required String userId}) {
    return (select(stepRecords)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  // =========================
  // GET ALL — filtered by userId
  // =========================

  Future<List<StepRecord>> getAllSteps({required String userId}) {
    return (select(stepRecords)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  // =========================
  // TODAY RECORD — filtered by userId + type
  // =========================

  Future<StepRecord?> getTodayRecord({
    required String userId,
    required String type,
  }) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final records = await (select(stepRecords)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) &
                tbl.type.equals(type) &
                tbl.date.isBiggerOrEqualValue(startOfDay) &
                tbl.date.isSmallerThanValue(endOfDay),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();

    return records.isEmpty ? null : records.first;
  }

  // =========================
  // UPDATE TODAY STEPS
  // =========================

  Future<void> updateTodaySteps(int id, int steps) async {
    await (update(stepRecords)..where((tbl) => tbl.id.equals(id))).write(
      StepRecordsCompanion(steps: Value(steps)),
    );
  }

  // =========================
  // MARK AS SYNCED
  // =========================

  Future<void> markAsSynced(int id) async {
    await (update(stepRecords)..where((tbl) => tbl.id.equals(id))).write(
      const StepRecordsCompanion(synced: Value(true)),
    );
  }

  // =========================
  // DELETE ALL (used on logout)
  // =========================

  Future<void> deleteAllSteps() async {
    await delete(stepRecords).go();
  }

  /// Delete only steps belonging to a specific user
  Future<void> deleteStepsForUser(String userId) async {
    await (delete(stepRecords)..where((t) => t.userId.equals(userId))).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'stepsync.db'));
    return NativeDatabase(file);
  });
}