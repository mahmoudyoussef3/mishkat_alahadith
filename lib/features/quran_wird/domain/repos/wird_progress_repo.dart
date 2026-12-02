import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/wird_day.dart';
import '../entities/wird_goals.dart';

/// The reader's daily goals and what they have done toward them, kept on
/// the device.
abstract class WirdProgressRepo {
  Future<ApiResult<WirdGoals>> getGoals();

  Future<ApiResult<void>> saveGoals(WirdGoals goals);

  /// Every day on record, in no particular order.
  Future<ApiResult<List<WirdDay>>> getDays();

  /// Replaces the day of [date] with `change(current)` as one step, from an
  /// empty day when none is on record.
  ///
  /// Concurrent updates run one after another, each seeing the result of the
  /// one before, so two writers can never both read the same old day.
  Future<ApiResult<void>> updateDay(
    DateTime date,
    WirdDay Function(WirdDay current) change,
  );

  /// Sends an event after each write, so what shows the progress can read
  /// it again.
  Stream<void> get changes;
}
