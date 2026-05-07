import 'dart:io' show Platform;

/// Placeholder for Apple Health / HealthKit sync.
/// Wire the `health` package and enable the HealthKit capability when ready.
class HealthSyncService {
  bool get isIos => Platform.isIOS;

  Future<bool> requestAuthorization() async {
    return false;
  }

  Future<void> writeWorkoutSummary({
    required DateTime start,
    required DateTime end,
    required double totalVolumeKg,
  }) async {}
}
