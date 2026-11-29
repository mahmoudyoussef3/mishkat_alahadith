part of 'dua_detail_cubit.dart';

@immutable
sealed class DuaDetailState {
  const DuaDetailState();
}

final class DuaDetailLoading extends DuaDetailState {
  const DuaDetailLoading();
}

final class DuaDetailLoaded extends DuaDetailState {
  final Dua dua;
  final DuaCategory category;

  /// The duas of [category] in order, to step through; only [dua] until
  /// they have loaded.
  final List<Dua> siblings;

  /// Where [dua] stands in [siblings].
  final int index;

  const DuaDetailLoaded({
    required this.dua,
    required this.category,
    required this.siblings,
    required this.index,
  });

  bool get hasPrevious => index > 0;
  bool get hasNext => index < siblings.length - 1;

  /// Whether [siblings] has more than the one shown.
  bool get canStep => siblings.length > 1;

  DuaDetailLoaded at(int index) => DuaDetailLoaded(
    dua: siblings[index],
    category: category,
    siblings: siblings,
    index: index,
  );
}

/// No dua has the id asked for.
final class DuaDetailNotFound extends DuaDetailState {
  const DuaDetailNotFound();
}

final class DuaDetailFailure extends DuaDetailState {
  final String message;

  const DuaDetailFailure(this.message);
}
