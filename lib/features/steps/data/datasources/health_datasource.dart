import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

abstract class HealthDataSource {
  Future<int> getTodaySteps();
}

class HealthDataSourceImpl
    implements HealthDataSource {
  final Health health;

  HealthDataSourceImpl(this.health);

  @override
  Future<int> getTodaySteps() async {
    // Android Activity Recognition Permission
    final permission =
        await Permission.activityRecognition.request();

    if (!permission.isGranted) {
      throw Exception(
        'Activity Recognition Permission Denied',
      );
    }

    final types = [
      HealthDataType.STEPS,
    ];

    final permissions = [
      HealthDataAccess.READ,
    ];

    final authorized =
        await health.requestAuthorization(
      types,
      permissions: permissions,
    );

    if (!authorized) {
      throw Exception(
        'Health Permission Denied',
      );
    }

    final now = DateTime.now();

    final start = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final totalSteps =
        await health.getTotalStepsInInterval(
      start,
      now,
    );

    return totalSteps ?? 0;
  }
}