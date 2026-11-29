part of 'qibla_cubit.dart';

@immutable
sealed class QiblaState {
  const QiblaState();
}

final class QiblaLoading extends QiblaState {
  const QiblaLoading();
}

final class QiblaLoaded extends QiblaState {
  final QiblaDirection direction;
  final TimetableLocation location;

  const QiblaLoaded({required this.direction, required this.location});
}

final class QiblaFailure extends QiblaState {
  final String message;

  const QiblaFailure(this.message);
}
