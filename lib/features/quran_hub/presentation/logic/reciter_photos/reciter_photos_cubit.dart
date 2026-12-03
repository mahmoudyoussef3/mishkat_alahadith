import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../../../domain/entities/reciter_portrait.dart';
import '../../../domain/usecases/reciter_photos_use_case.dart';

/// The available portraits by reciter ID.
///
/// There is no failed state on purpose: a reciter without a photo is drawn
/// as a lettered avatar, so a load that fails and one that finds nothing
/// look alike on screen.
@immutable
class ReciterPhotos {
  final Map<int, ReciterPortrait> portraits;

  const ReciterPhotos([this.portraits = const {}]);

  ReciterPortrait? portraitOf(int reciterId) => portraits[reciterId];

  @override
  bool operator ==(Object other) =>
      other is ReciterPhotos && mapEquals(other.portraits, portraits);

  @override
  int get hashCode => Object.hashAllUnordered(
    portraits.entries.map((e) => Object.hash(e.key, e.value)),
  );
}

class ReciterPhotosCubit extends Cubit<ReciterPhotos> {
  final GetReciterPhotosUseCase _getPhotos;

  ReciterPhotosCubit(this._getPhotos) : super(const ReciterPhotos());

  Future<void> load() async {
    final result = await _getPhotos();
    if (isClosed) return;
    if (result case ApiSuccess(:final data)) emit(ReciterPhotos(data));
  }
}
