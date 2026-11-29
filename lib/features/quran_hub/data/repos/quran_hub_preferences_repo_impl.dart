import 'package:mishkat_almasabih/core/networking/api_error_handler.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import '../../domain/entities/hub_listening.dart';
import '../../domain/entities/hub_reading.dart';
import '../../domain/repos/quran_hub_repos.dart';
import '../datasources/quran_hub_preferences_local_datasource.dart';

/// [QuranHubPreferencesRepo] on the device. A damaged document reads as the
/// defaults, never as a failure: preferences are a convenience.
class QuranHubPreferencesRepoImpl implements QuranHubPreferencesRepo {
  final QuranHubPreferencesLocalDataSource _local;

  QuranHubPreferencesRepoImpl(this._local);

  @override
  Future<ApiResult<ListenPreferences>> getListenPreferences() =>
      guardApiCall(() async {
        final json = await _local.read(
          QuranHubPreferencesLocalDataSource.listenKey,
        );
        return json == null ? ListenPreferences.defaults : listenFrom(json);
      });

  @override
  Future<ApiResult<void>> saveListenPreferences(ListenPreferences preferences) =>
      guardApiCall(
        () => _local.write(
          QuranHubPreferencesLocalDataSource.listenKey,
          listenToJson(preferences),
        ),
      );

  @override
  Future<ApiResult<ReadingPreferences>> getReadingPreferences() =>
      guardApiCall(() async {
        final json = await _local.read(
          QuranHubPreferencesLocalDataSource.readingKey,
        );
        return json == null ? ReadingPreferences.defaults : readingFrom(json);
      });

  @override
  Future<ApiResult<void>> saveReadingPreferences(
    ReadingPreferences preferences,
  ) => guardApiCall(
    () => _local.write(
      QuranHubPreferencesLocalDataSource.readingKey,
      readingToJson(preferences),
    ),
  );

  static Map<String, dynamic> listenToJson(ListenPreferences p) => {
    'reciterId': p.reciterId,
    'mode': p.mode.name,
    'speed': p.speed.name,
    'repeat': p.repeat.name,
    'shuffle': p.shuffle,
    'favorites': p.favoriteSurahs,
    if (p.last case final last?)
      'last': {'surah': last.surahNumber, 'reciterId': last.reciterId},
  };

  static ListenPreferences listenFrom(Map<String, dynamic> json) {
    T byName<T extends Enum>(List<T> values, String? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;
    final last = json.objectOrNull('last');
    final lastSurah = last?.intOrNull('surah');
    final lastReciter = last?.intOrNull('reciterId');
    return ListenPreferences(
      reciterId:
          json.intOrNull('reciterId') ?? ListenPreferences.defaultReciterId,
      mode: byName(ListenMode.values, json.stringOrNull('mode'), ListenMode.surah),
      speed: byName(
        ListenSpeed.values,
        json.stringOrNull('speed'),
        ListenSpeed.normal,
      ),
      repeat: byName(
        ListenRepeat.values,
        json.stringOrNull('repeat'),
        ListenRepeat.off,
      ),
      shuffle: json.flag('shuffle'),
      favoriteSurahs: switch (json['favorites']) {
        final List<dynamic> list => [
          for (final surah in list)
            if (surah is int && surah >= 1 && surah <= 114) surah,
        ],
        _ => const [],
      },
      last:
          lastSurah != null &&
                  lastReciter != null &&
                  lastSurah >= 1 &&
                  lastSurah <= 114
              ? ListenHistory(surahNumber: lastSurah, reciterId: lastReciter)
              : null,
    );
  }

  static Map<String, dynamic> readingToJson(ReadingPreferences p) => {
    'script': p.script.key,
    'translation': p.translation.key,
    'showTranslation': p.showTranslation,
    'showTransliteration': p.showTransliteration,
    'arabicScale': p.arabicScale,
  };

  static ReadingPreferences readingFrom(Map<String, dynamic> json) =>
      ReadingPreferences(
        script: QuranScript.fromKey(json.stringOrNull('script')),
        translation: QuranTranslation.fromKey(json.stringOrNull('translation')),
        showTranslation: json.flag('showTranslation', fallback: true),
        showTransliteration: json.flag('showTransliteration'),
      ).copyWith(arabicScale: json.doubleOrNull('arabicScale') ?? 1.0);
}
