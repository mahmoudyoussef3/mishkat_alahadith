import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_insights.dart';

import '../entities/quran_now_playing.dart';

/// What only the "مشكاة اليوم" home screen widget shows: the Quran wird and
/// the recitation playing. Its prayer times, daily ayah and daily hadith are
/// those their own widgets are given.
abstract class DashboardWidgetRepo {
  /// The recitation of the Quran on the app's player; null while there is
  /// none. Sends what holds now on listening, then each change.
  Stream<QuranNowPlaying?> watchQuranNowPlaying();

  /// Shows today's wird from [insights]: progress toward each goal and the
  /// streak.
  Future<ApiResult<void>> showWird(WirdInsights insights);

  /// Shows [nowPlaying], with its controls, in place of the wird; the wird
  /// again when null.
  Future<ApiResult<void>> showNowPlaying(QuranNowPlaying? nowPlaying);
}
