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
}

@DriftDatabase(
  tables: [
    StepRecords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // =========================
  // INSERT
  // =========================

  Future<int> insertStep(
    StepRecordsCompanion step,
  ) {
    return into(stepRecords).insert(step);
  }

  // =========================
  // WATCH (Reactive Stream)
  // =========================

  Stream<List<StepRecord>> watchAllSteps() {
    return (select(stepRecords)
          ..orderBy([
            (t) => OrderingTerm.desc(
                  t.date,
                ),
          ]))
        .watch();
  }

  // =========================
  // GET ALL
  // =========================

  Future<List<StepRecord>> getAllSteps() {
    return (select(stepRecords)
          ..orderBy([
            (t) => OrderingTerm.desc(
                  t.date,
                ),
          ]))
        .get();
  }

  // =========================
  // LAST 7 DAYS
  // =========================

  Future<List<StepRecord>> getLast7DaysSteps() {
    return (select(stepRecords)
          ..orderBy([
            (t) => OrderingTerm.desc(
                  t.date,
                ),
          ])
          ..limit(7))
        .get();
  }

  // =========================
  // TODAY RECORD
  // =========================

  Future<StepRecord?> getTodayRecord() async {
  final now = DateTime.now();

  final startOfDay = DateTime(
    now.year,
    now.month,
    now.day,
  );

  final endOfDay = startOfDay.add(
    const Duration(days: 1),
  );

  final records =
      await ((select(stepRecords)
            ..where(
              (tbl) =>
                  tbl.date.isBiggerOrEqualValue(
                    startOfDay,
                  ) &
                  tbl.date.isSmallerThanValue(
                    endOfDay,
                  ),
            ))
          ..orderBy([
            (t) => OrderingTerm.desc(
                  t.date,
                ),
          ]))
          .get();

  if (records.isEmpty) {
    return null;
  }

  return records.first;
}

  // =========================
  // UPDATE TODAY STEPS
  // =========================

  Future<void> updateTodaySteps(
    int id,
    int steps,
  ) async {
    await (update(stepRecords)
          ..where(
            (tbl) => tbl.id.equals(id),
          ))
        .write(
      StepRecordsCompanion(
        steps: Value(steps),
      ),
    );
  }

  // =========================
  // MARK AS SYNCED
  // =========================

  Future<void> markAsSynced(
    int id,
  ) async {
    await (update(stepRecords)
          ..where(
            (tbl) => tbl.id.equals(id),
          ))
        .write(
      const StepRecordsCompanion(
        synced: Value(true),
      ),
    );
  }

  // =========================
  // DELETE ALL
  // =========================

  Future<void> deleteAllSteps() async {
    await delete(stepRecords).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(
    () async {
      final dir =
          await getApplicationDocumentsDirectory();

      final file = File(
        p.join(
          dir.path,
          'stepsync.db',
        ),
      );

      return NativeDatabase(file);
    },
  );
}