import 'package:pedometer/pedometer.dart';

abstract class PedometerDataSource {
  Stream<int> getStepCountStream();
}

class PedometerDataSourceImpl
    implements PedometerDataSource {

  @override
  Stream<int> getStepCountStream() {
    return Pedometer.stepCountStream.map(
      (event) => event.steps,
    );
  }
}