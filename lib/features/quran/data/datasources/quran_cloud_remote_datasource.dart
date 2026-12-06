import 'package:dio/dio.dart';

import '../../domain/entities/recitation_settings.dart';
import '../models/quran_cloud_models.dart';

/// A response that is not what the service promises.
class QuranCloudFormatException implements Exception {
  final String message;

  const QuranCloudFormatException(this.message);

  @override
  String toString() => 'QuranCloudFormatException: $message';
}

/// AlQuran Cloud (https://alquran.cloud/api).
///
/// Every answer comes as `{code, status, data}`. Two quirks shape this
/// class: an unknown edition is quietly swapped for the default Arabic text
/// rather than refused, so callers check the edition that came back; and a
/// search that finds nothing answers 404, which is read here as no matches.
///
/// Throws [DioException] when the request fails, [ArgumentError] for an
/// identifier that could reshape the request, and
/// [QuranCloudFormatException] for an answer it cannot read.
class QuranCloudRemoteDataSource {
  static const String baseUrl = 'https://api.alquran.cloud/v1/';

  /// QuranHub's documented REST gateway for recitation.
  static const audioBaseUrl = 'https://api.qurani.ai/gw/qh/v1/';
  static const _hafsSuffix = '.hafs';

  final Dio _dio;
  Future<List<QuranEditionModel>>? _audioEditions;

  /// [_dio] must carry no app headers: the service is a third party, with
  /// no business seeing the user's session token.
  QuranCloudRemoteDataSource(this._dio);

  /// Keep the app's saved Hafs identifiers stable across providers.
  static String reciterId(String edition) =>
      edition.endsWith(_hafsSuffix)
          ? edition.substring(0, edition.length - _hafsSuffix.length)
          : edition;

  static String _audioEditionId(String reciter) {
    _checkEdition(reciter);
    return '${reciterId(reciter)}$_hafsSuffix';
  }

  /// Qurani.ai groups file layouts by edition for the Hafs narration.
  Future<List<QuranEditionModel>> audioEditions() =>
      _audioEditions ??= _loadAudioEditions();

  Future<List<QuranEditionModel>> _loadAudioEditions() async {
    try {
      final data = await _get('edition/audio/narrator/quran-hafs', audio: true);
      if (data is! List) {
        throw const QuranCloudFormatException('audio editions');
      }
      final editions = <String, QuranEditionModel>{};
      for (final entry in data) {
        if (entry is! Map<String, dynamic>) continue;
        final id = entry['identifier'];
        if (id is! String ||
            !id.endsWith(_hafsSuffix) ||
            !RecitationSettings.isValidEditionId(id) ||
            entry['language'] != 'ar' ||
            entry['format'] != 'audio') {
          continue;
        }
        final model = QuranEditionModel.tryFromJson({
          ...entry,
          'identifier': reciterId(id),
        });
        if (model != null && (model.hasAyahAudio || model.hasSurahAudio)) {
          editions[model.identifier] = model;
        }
      }
      if (editions.isEmpty) {
        throw const QuranCloudFormatException('No Hafs reciters');
      }
      return editions.values.toList(growable: false);
    } catch (_) {
      _audioEditions = null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> audioDivision(
    String division,
    int number,
    String reciter,
  ) async {
    final id = _audioEditionId(reciter);
    final data = await _get('$division/$number/$id', audio: true);
    if (data is! Map<String, dynamic> ||
        !_isAudioEdition(data['edition'], id)) {
      throw const QuranCloudFormatException('Unexpected audio edition');
    }
    return data;
  }

  Future<List<Map<String, dynamic>>> ayahAudioEditions(
    int surah,
    int ayah,
    Iterable<String> reciters,
  ) async {
    final ids = reciters.map(_audioEditionId).toSet();
    if (ids.isEmpty) return const [];
    final data = await _get(
      'ayah/$surah:$ayah/editions/${ids.join(',')}',
      audio: true,
    );
    return [
      for (final entry in data is List ? data : [data])
        if (entry is Map<String, dynamic> &&
            _isAudioEdition(entry['edition']) &&
            ids.contains((entry['edition'] as Map)['identifier']))
          entry,
    ];
  }

  static bool _isAudioEdition(Object? edition, [String? id]) =>
      edition is Map &&
      edition['format'] == 'audio' &&
      (id == null || edition['identifier'] == id);

  Future<List<Map<String, dynamic>>> surahCatalog() async {
    final data = await _get('surah');
    if (data is! List) throw const FormatException('Surah catalog');
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> divisionData(
    String division,
    int number,
    String edition,
  ) async {
    _checkEdition(edition);
    final data = await _get('$division/$number/$edition');
    if (data is! Map<String, dynamic>) {
      throw const QuranCloudFormatException('division');
    }
    return data;
  }

  Future<Map<String, dynamic>> ayahData(
    String reference,
    String edition,
  ) async {
    _checkEdition(edition);
    return await _get('ayah/$reference/$edition') as Map<String, dynamic>;
  }

  /// Editions in [format] (`text`, `audio`) of [type] (`tafsir`,
  /// `versebyverse`).
  Future<List<QuranEditionModel>> getEditions({
    required String format,
    String? type,
  }) async {
    final data = await _get(
      'edition',
      query: {'format': format, if (type != null) 'type': type},
    );
    if (data is! List) throw const QuranCloudFormatException('editions');
    return [
      for (final entry in data)
        if (QuranEditionModel.tryFromJson(entry) case final edition?) edition,
    ];
  }

  /// The ayahs of one surah, page, juz or hizb quarter in [edition].
  /// [division] is the service's name for it: `surah`, `page`, `juz` or
  /// `hizbQuarter`.
  Future<CloudAyahGroupModel> getDivision(
    String division,
    int number,
    String edition,
  ) async {
    final data = await divisionData(division, number, edition);
    return CloudAyahGroupModel.tryFromJson(data) ??
        (throw const QuranCloudFormatException('division'));
  }

  /// One ayah in each of [editions], each naming its edition.
  Future<List<CloudAyahModel>> getAyahEditions(
    int ayah,
    List<String> editions,
  ) async {
    editions.forEach(_checkEdition);
    final data = await _get('ayah/$ayah/editions/${editions.join(',')}');
    return switch (data) {
      final List<dynamic> list => CloudAyahModel.listFromJson(list),
      final Map<String, dynamic> single => CloudAyahModel.listFromJson([
        single,
      ]),
      _ => throw const QuranCloudFormatException('ayah editions'),
    };
  }

  /// [limit] ayahs of a surah from [offset] (from 0), once per edition.
  Future<List<CloudAyahGroupModel>> getSurahEditions(
    int surah,
    List<String> editions, {
    required int offset,
    required int limit,
  }) async {
    editions.forEach(_checkEdition);
    final data = await _get(
      'surah/$surah/editions/${editions.join(',')}',
      query: {'offset': offset, 'limit': limit},
    );
    final groups = switch (data) {
      final List<dynamic> list => list,
      final Map<String, dynamic> single => [single],
      _ => throw const QuranCloudFormatException('surah editions'),
    };
    return [
      for (final group in groups)
        if (CloudAyahGroupModel.tryFromJson(group) case final model?) model,
    ];
  }

  /// The passages of [edition] containing [query], [limit] from [offset].
  Future<CloudSearchModel> search(
    String query,
    String edition, {
    required int offset,
    required int limit,
  }) async {
    _checkEdition(edition);
    try {
      final data = await _get(
        'search/${Uri.encodeComponent(query)}/all/$edition',
        query: {'offset': offset, 'limit': limit},
      );
      return CloudSearchModel.tryFromJson(data) ??
          (throw const QuranCloudFormatException('search'));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return CloudSearchModel.empty;
      rethrow;
    }
  }

  Future<CloudAyahModel> getRandomAyah(String edition) async {
    _checkEdition(edition);
    final data = await _get('ayah/random/$edition');
    return CloudAyahModel.tryFromJson(data) ??
        (throw const QuranCloudFormatException('random ayah'));
  }

  /// Where each hizb quarter begins, from the service's metadata.
  Future<List<({int surah, int ayah})>> getHizbQuarterStarts() async {
    final data = await _get('meta');
    final references = switch (data) {
      {'hizbQuarters': {'references': final List<dynamic> refs}} => refs,
      _ => throw const QuranCloudFormatException('meta'),
    };
    return [
      for (final ref in references)
        switch (ref) {
          {'surah': final int surah, 'ayah': final int ayah} => (
            surah: surah,
            ayah: ayah,
          ),
          _ => throw const QuranCloudFormatException('hizb reference'),
        },
    ];
  }

  /// The `data` of a successful answer.
  Future<Object?> _get(
    String path, {
    Map<String, Object>? query,
    bool audio = false,
  }) async {
    final response = await _dio.get<Object?>(
      '${audio ? audioBaseUrl : baseUrl}$path',
      queryParameters: query,
    );
    return switch (response.data) {
      {'code': 200, 'data': final Object? data} => data,
      _ => throw QuranCloudFormatException('envelope of $path'),
    };
  }

  static void _checkEdition(String edition) {
    if (!RecitationSettings.isValidEditionId(edition)) {
      throw ArgumentError.value(edition, 'edition', 'Not an edition id');
    }
  }
}
