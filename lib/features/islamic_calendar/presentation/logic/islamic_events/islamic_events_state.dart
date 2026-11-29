part of 'islamic_events_cubit.dart';

@immutable
sealed class IslamicEventsState {
  const IslamicEventsState();
}

final class IslamicEventsLoading extends IslamicEventsState {
  const IslamicEventsLoading();
}

final class IslamicEventsLoaded extends IslamicEventsState {
  final IslamicEventsOverview overview;

  const IslamicEventsLoaded(this.overview);
}

final class IslamicEventsFailure extends IslamicEventsState {
  /// In Arabic, for the reader.
  final String message;

  const IslamicEventsFailure(this.message);
}
