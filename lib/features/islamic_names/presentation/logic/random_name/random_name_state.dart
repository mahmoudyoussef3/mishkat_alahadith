part of 'random_name_cubit.dart';

@immutable
sealed class RandomNameState {
  /// Whom the name is for; null for either.
  final NameGender? gender;

  const RandomNameState({this.gender});
}

final class RandomNameLoading extends RandomNameState {
  /// The name shown before, kept on screen while another loads.
  final IslamicName? previous;

  const RandomNameLoading({super.gender, this.previous});
}

final class RandomNameLoaded extends RandomNameState {
  final IslamicName name;

  const RandomNameLoaded({required this.name, super.gender});
}

final class RandomNameFailure extends RandomNameState {
  final String message;

  const RandomNameFailure({required this.message, super.gender});
}
