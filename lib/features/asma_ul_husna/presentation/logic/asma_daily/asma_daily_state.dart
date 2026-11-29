part of 'asma_daily_cubit.dart';

@immutable
sealed class AsmaDailyState {
  const AsmaDailyState();
}

final class AsmaDailyLoading extends AsmaDailyState {
  const AsmaDailyLoading();
}

final class AsmaDailyLoaded extends AsmaDailyState {
  final AsmaDailyNames daily;

  const AsmaDailyLoaded(this.daily);
}

final class AsmaDailyEmpty extends AsmaDailyState {
  const AsmaDailyEmpty();
}

final class AsmaDailyFailure extends AsmaDailyState {
  final String message;

  const AsmaDailyFailure(this.message);
}
