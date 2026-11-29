import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hub_audio.dart';
import '../entities/hub_catalog.dart';
import '../entities/hub_listening.dart';
import '../entities/hub_reading.dart';
import '../entities/hub_study.dart';

/// The Quran as UmmahAPI serves it: the catalogue, verses with their
/// translations, audio from its reciters, and word-by-word study.
abstract class QuranHubRepo {
  Future<ApiResult<QuranLibraryInfo>> getLibraryInfo();

  Future<ApiResult<List<HubSurah>>> getSurahs();

  Future<ApiResult<List<HubReciter>>> getReciters();

  /// [surah] in [script], translated by [translation], each verse with the
  /// audio of [reciterId] when given.
  Future<ApiResult<SurahReading>> getSurahReading(
    int surah, {
    required QuranScript script,
    required QuranTranslation translation,
    int? reciterId,
  });

  /// One ayah with every translation.
  Future<ApiResult<AyahDetail>> getAyahDetail(
    int surah,
    int ayah, {
    required QuranScript script,
  });

  Future<ApiResult<FeaturedAyah>> getRandomAyah();

  /// Verses whose translation (or transliteration) mentions [query]; in
  /// every translation when [translation] is null.
  Future<ApiResult<HubSearchResults>> search(
    String query, {
    QuranTranslation? translation,
    int limit,
  });

  Future<ApiResult<JuzReading>> getJuz(int juz);

  Future<ApiResult<MushafPageWords>> getMushafPage(int page);

  Future<ApiResult<AyahWords>> getAyahWords(int surah, int ayah);

  Future<ApiResult<SurahWords>> getSurahWords(int surah);

  /// [surah] recited by [reciterId]: one file and ayah by ayah.
  Future<ApiResult<SurahAudio>> getSurahAudio(int surah, int reciterId);

  /// [surah]'s whole-surah file from every reciter.
  Future<ApiResult<SurahRecitations>> getSurahRecitations(int surah);

  /// One ayah from every reciter.
  Future<ApiResult<List<ReciterAyahAudio>>> getAyahRecitations(
    int surah,
    int ayah,
  );
}

/// Study aids: similar verses for the huffaz, and tafsir.
abstract class QuranStudyRepo {
  Future<ApiResult<MutashabihatOverview>> getMutashabihatOverview();

  Future<ApiResult<MutashabihEntry>> getRandomMutashabih();

  Future<ApiResult<MutashabihatPage>> getSurahMutashabihat(
    int surah, {
    required int page,
    int limit,
  });

  /// The verses similar to one ayah; null when none are known.
  Future<ApiResult<MutashabihEntry?>> getAyahMutashabihat(int surah, int ayah);

  Future<ApiResult<List<TafsirSource>>> getTafsirSources();

  /// One ayah's tafsir from [sourceKey]; every source when null.
  Future<ApiResult<List<AyahTafsir>>> getAyahTafsir(
    int surah,
    int ayah, {
    String? sourceKey,
  });

  Future<ApiResult<SurahTafsir>> getSurahTafsir(int surah, String sourceKey);
}

/// What the listener and the reader chose, kept on the device.
abstract class QuranHubPreferencesRepo {
  Future<ApiResult<ListenPreferences>> getListenPreferences();

  Future<ApiResult<void>> saveListenPreferences(ListenPreferences preferences);

  Future<ApiResult<ReadingPreferences>> getReadingPreferences();

  Future<ApiResult<void>> saveReadingPreferences(
    ReadingPreferences preferences,
  );
}

/// The hub's hold on the app's one player, shared with the mushaf's
/// recitation and the azkar, so two can never play at once.
abstract class QuranListenPlayerRepo {
  /// Replaces whatever plays with [tracks] from [startIndex], each looped
  /// when [loopEach], at [speed].
  Future<ApiResult<void>> play(
    List<ListenTrack> tracks, {
    required int startIndex,
    required bool loopEach,
    required ListenSpeed speed,
  });

  Future<ApiResult<void>> pause();

  Future<ApiResult<void>> resume();

  /// Silences the player while the next surah loads, keeping its controls
  /// outside the app up.
  Future<ApiResult<void>> standBy();

  Future<ApiResult<void>> stop();

  Future<ApiResult<void>> skipTo(int index);

  Future<ApiResult<void>> seek(String url, Duration position);

  Future<ApiResult<void>> setSpeed(ListenSpeed speed);

  ListenProgress? get progress;

  /// Status and entry; failures arrive as errors carrying a `Failure`.
  Stream<ListenPlayback> watch();

  Stream<ListenCommand> commands();

  /// Each time something else takes the player.
  Stream<void> takenOver();
}
