import '../../domain/entities/azkar_audio.dart';
import '../../domain/entities/azkar_category.dart';
import '../../domain/entities/azkar_day_progress.dart';
import '../../domain/entities/zikr.dart';
import '../models/azkar_audio_track_model.dart';
import '../models/azkar_category_model.dart';
import '../models/azkar_progress_model.dart';

/// The chapters, in source order.
List<AzkarCategory> mapAzkarCatalog(List<AzkarCategoryModel> categories) =>
    List.unmodifiable([for (final category in categories) category.toEntity()]);

extension AzkarCategoryModelMapper on AzkarCategoryModel {
  AzkarCategory toEntity() => AzkarCategory(
    id: id,
    title: title,
    audioFile: audioFile,
    azkar: List.unmodifiable([for (final zikr in azkar) zikr.toEntity()]),
  );
}

extension ZikrModelMapper on ZikrModel {
  Zikr toEntity() =>
      Zikr(id: id, text: text, count: count, audioFile: audioFile);
}

extension AzkarProgressModelMapper on AzkarProgressModel {
  /// Null when the stored day cannot be read.
  AzkarDayProgress? toEntity() {
    final parsed = DateTime.tryParse(day);
    if (parsed == null) return null;
    return AzkarDayProgress(
      day: AzkarDayProgress.dayOf(parsed),
      counts: Map.unmodifiable({
        for (final MapEntry(key: categoryId, value: category) in counts.entries)
          categoryId: Map<int, int>.unmodifiable(category),
      }),
    );
  }
}

extension AzkarDayProgressMapper on AzkarDayProgress {
  AzkarProgressModel toModel() => AzkarProgressModel(
    day:
        '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}',
    counts: counts,
  );
}

extension AzkarAudioTrackModelMapper on AzkarAudioTrackModel {
  AzkarAudioTrack toEntity() => AzkarAudioTrack(
    audioFile: audioFile,
    categoryId: categoryId,
    zikrId: zikrId,
    categoryTitle: categoryTitle,
    zikrNumber: zikrNumber,
  );
}

extension AzkarAudioTrackMapper on AzkarAudioTrack {
  AzkarAudioTrackModel toModel() => AzkarAudioTrackModel(
    audioFile: audioFile,
    categoryId: categoryId,
    zikrId: zikrId,
    categoryTitle: categoryTitle,
    zikrNumber: zikrNumber,
  );
}
