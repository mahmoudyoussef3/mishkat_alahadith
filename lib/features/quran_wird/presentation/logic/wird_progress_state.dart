part of 'wird_progress_cubit.dart';

sealed class WirdProgressState {
  const WirdProgressState();
}

final class WirdProgressLoading extends WirdProgressState {
  const WirdProgressLoading();
}

final class WirdProgressLoaded extends WirdProgressState {
  final WirdInsights insights;

  /// Whether a recitation is sounding now, so the listening time is
  /// growing.
  final bool isListening;

  /// The mushaf page the reader stopped on; null before they have read.
  final int? lastReadPage;

  const WirdProgressLoaded(
    this.insights, {
    this.isListening = false,
    this.lastReadPage,
  });

  WirdProgressLoaded withListening(bool value) => WirdProgressLoaded(
    insights,
    isListening: value,
    lastReadPage: lastReadPage,
  );
}

final class WirdProgressFailed extends WirdProgressState {
  final String message;

  const WirdProgressFailed(this.message);
}
