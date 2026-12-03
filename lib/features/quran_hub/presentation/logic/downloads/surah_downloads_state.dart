part of 'surah_downloads_cubit.dart';

/// Where one surah by one reciter stands with the device.
@immutable
sealed class SurahDownloadStatus {
  const SurahDownloadStatus();
}

final class SurahNotDownloaded extends SurahDownloadStatus {
  const SurahNotDownloaded();

  @override
  bool operator ==(Object other) => other is SurahNotDownloaded;

  @override
  int get hashCode => (SurahNotDownloaded).hashCode;
}

final class SurahDownloading extends SurahDownloadStatus {
  /// How much has arrived, 0‥1; null while the file's size is unknown.
  final double? progress;

  const SurahDownloading(this.progress);

  @override
  bool operator ==(Object other) =>
      other is SurahDownloading && other.progress == progress;

  @override
  int get hashCode => progress.hashCode;
}

final class SurahDownloaded extends SurahDownloadStatus {
  final DownloadedSurah download;

  const SurahDownloaded(this.download);

  @override
  bool operator ==(Object other) =>
      other is SurahDownloaded && other.download == download;

  @override
  int get hashCode => download.hashCode;
}

/// The surahs on the device and the downloads under way.
@immutable
class SurahDownloads {
  final Map<SurahDownloadKey, DownloadedSurah> saved;

  /// Each download under way with its progress, as [SurahDownloading] has
  /// it.
  final Map<SurahDownloadKey, double?> running;

  const SurahDownloads({this.saved = const {}, this.running = const {}});

  SurahDownloadStatus statusOf(int surah, int reciterId) {
    final key = (surah: surah, reciterId: reciterId);
    if (running.containsKey(key)) return SurahDownloading(running[key]);
    final download = saved[key];
    return download == null
        ? const SurahNotDownloaded()
        : SurahDownloaded(download);
  }

  SurahDownloads copyWith({
    Map<SurahDownloadKey, DownloadedSurah>? saved,
    Map<SurahDownloadKey, double?>? running,
  }) => SurahDownloads(
    saved: saved ?? this.saved,
    running: running ?? this.running,
  );

  @override
  bool operator ==(Object other) =>
      other is SurahDownloads &&
      mapEquals(other.saved, saved) &&
      mapEquals(other.running, running);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(
      saved.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAllUnordered(
      running.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}
