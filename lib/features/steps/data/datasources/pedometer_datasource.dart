import 'package:pedometer/pedometer.dart';

abstract class PedometerDataSource {
  Stream<int> getStepCountStream();
  void resetBaseline(); // expose this
}

class PedometerDataSourceImpl implements PedometerDataSource {
  int? _baseline;

  @override
  void resetBaseline() {
    _baseline = null;
  }

  @override
  Stream<int> getStepCountStream() {
    return Pedometer.stepCountStream.map((event) {
      _baseline ??= event.steps;
      return event.steps - _baseline!;
    });
  }
}