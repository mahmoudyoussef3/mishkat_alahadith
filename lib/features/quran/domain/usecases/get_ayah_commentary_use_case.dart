import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/quran_commentary.dart';
import '../entities/quran_metrics.dart';
import '../entities/recitation_settings.dart';
import '../repos/quran_cloud_repo.dart';

/// The reader's tafsir of one ayah.
class GetAyahCommentaryUseCase {
  final QuranCloudRepo _repo;

  GetAyahCommentaryUseCase(this._repo);

  Future<ApiResult<AyahCommentary>> call(
    int ayahId,
    CommentarySettings settings,
  ) async {
    final ids = settings.editionIds;
    if (!QuranMetrics.isValidAyahId(ayahId) ||
        !ids.every(RecitationSettings.isValidEditionId)) {
      return const ApiResult.failure(UnexpectedFailure());
    }
    final result = await _repo.getAyahTexts(ayahId, ids);
    return switch (result) {
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(data: final texts) => ApiResult.success(
        commentaryOf(ayahId, texts, settings),
      ),
    };
  }

  /// Picks from [texts] the passage of the tafsir [settings] asked for.
  static AyahCommentary commentaryOf(
    int ayahId,
    Iterable<EditionText> texts,
    CommentarySettings settings,
  ) {
    final tafsir =
        texts
            .where(
              (t) =>
                  t.edition.identifier == settings.tafsirId &&
                  t.text.trim().isNotEmpty,
            )
            .firstOrNull;
    return AyahCommentary(ayahId: ayahId, tafsir: tafsir);
  }
}
