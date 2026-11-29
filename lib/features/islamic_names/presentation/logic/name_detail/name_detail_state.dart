part of 'name_detail_cubit.dart';

@immutable
sealed class NameDetailState {
  const NameDetailState();

  /// The number of the name shown or asked for.
  int get id;
}

final class NameDetailLoading extends NameDetailState {
  @override
  final int id;

  /// The name as the previous screen had it, shown while it loads.
  final IslamicName? preview;

  const NameDetailLoading({required this.id, this.preview});
}

final class NameDetailLoaded extends NameDetailState {
  final IslamicName name;

  const NameDetailLoaded(this.name);

  @override
  int get id => name.id;
}

final class NameDetailFailure extends NameDetailState {
  @override
  final int id;
  final String message;

  const NameDetailFailure({required this.id, required this.message});
}
