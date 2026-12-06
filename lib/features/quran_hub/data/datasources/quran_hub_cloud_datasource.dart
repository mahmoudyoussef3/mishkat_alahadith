import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';
import 'package:mishkat_almasabih/features/quran/data/datasources/quran_cloud_remote_datasource.dart';
import 'package:mishkat_almasabih/features/quran/data/models/quran_cloud_models.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_edition.dart';

/// Adapts AlQuran Cloud responses to the hub's cached payloads.
class QuranHubCloudDataSource {
  final QuranCloudRemoteDataSource _cloud;
  Future<List<QuranEditionModel>>? _audioCatalog;

  QuranHubCloudDataSource(this._cloud);

  Future<Map<String, dynamic>> info() async => {
    'scripts_available': ['uthmani', 'tajweed'],
    'reciters_available': (await _listedEditions()).length,
    'attribution': 'AlQuran Cloud',
  };

  Future<Map<String, dynamic>> surahs() async => {
    'surahs': (await _cloud.surahCatalog()).map(_surahInfo).toList(),
  };

  Future<Map<String, dynamic>> surah(
    int number, {
    required String script,
    int? reciterId,
  }) async {
    final edition = _textEdition(script);
    final data = await _division('surah', number, 114, edition);
    final verses = _verses(data);
    final first = verses.first.string('text');
    final audio =
        reciterId == null
            ? const <int, String>{}
            : {
              for (final ayah in (await surahAudio(
                number,
                reciterId: reciterId,
              )).objects('ayah_by_ayah'))
                ayah.integer('ayah'): ayah.string('audio_url'),
            };
    return {
      'surah': {
        ..._surahInfo(data, separateBasmala: !_hasBasmala(first)),
        'pages': [verses.first.integer('page'), verses.last.integer('page')],
      },
      'verses': [
        for (final verse in verses)
          {
            ..._verse(verse, parent: data),
            if (audio[verse.integer('numberInSurah')] case final url?)
              'audio': {'ayah_audio': url},
          },
      ],
    };
  }

  Future<Map<String, dynamic>> ayah(
    int surah,
    int ayah, {
    required String script,
  }) async {
    final edition = _textEdition(script);
    final data = await _cloud.ayahData(_reference(surah, ayah), edition);
    _checkEdition(data, edition);
    return _ayahDetail(data);
  }

  Future<Map<String, dynamic>> juz(int number) async {
    final data = await _division('juz', number, 30, 'quran-uthmani');
    return {
      'juz_number': number,
      'verses': _verses(data).map((verse) => _verse(verse)).toList(),
    };
  }

  Future<Map<String, dynamic>> page(int number) async {
    final data = await _division('page', number, 604, 'quran-tajweed');
    return {
      'page': number,
      'words': [
        for (final (index, verse) in _verses(data).indexed) ...[
          {
            'position': 1,
            'line_number': index + 1,
            'text_uthmani_tajweed': _markup(verse.string('text')),
          },
          {
            'position': 2,
            'line_number': index + 1,
            'char_type_name': 'end',
            'text_uthmani': '${verse.integer('numberInSurah')}',
          },
        ],
      ],
    };
  }

  Future<Map<String, dynamic>> reciters() async => {
    'reciters': (await _listedEditions()).map(_reciter).toList(),
  };

  Future<Map<String, dynamic>> surahAudio(int surah, {int? reciterId}) async {
    _checkRange(surah, 114);
    final editions = await _editions();
    if (reciterId == null) {
      final data = await _division('surah', surah, 114, 'quran-uthmani');
      return {
        'surah': _surahInfo(data),
        'reciters': _listed(editions).map(_reciter).toList(),
      };
    }

    final edition = editions.firstWhere(
      (edition) => _reciterId(edition.identifier) == reciterId,
    );
    final matchingEdition = _fullSurahEditions[edition.identifier];
    final (data, fullSurah) =
        await (
          _division('surah', surah, 114, edition.identifier),
          editions.any((item) => item.identifier == matchingEdition)
              ? _division('surah', surah, 114, matchingEdition!)
              : Future<Map<String, dynamic>?>.value(),
        ).wait;
    return {
      'surah': _surahInfo(data),
      'reciter': _reciter(edition),
      'full_surah_audio':
          _audioUrl(fullSurah ?? data) ??
          _fullSurahRecording(edition.identifier, surah),
      'ayah_by_ayah': [
        for (final verse in data.objects('ayahs'))
          if (_audioUrl(verse) case final String url)
            {
              'verse_key': "$surah:${verse.integer('numberInSurah')}",
              'ayah': verse.integer('numberInSurah'),
              'audio_url': url,
            },
      ],
    };
  }

  Future<Map<String, dynamic>> ayahAudio(int surah, int ayah) async {
    _reference(surah, ayah);
    final editions = {
      for (final edition in await _listedEditions())
        if (edition.type != 'surahbysurah') edition.identifier: edition,
    };
    final audio = await _cloud.verseEditions(
      surah,
      ayah,
      editions.keys.toList(),
    );
    return {
      'reciters': [
        for (final verse in audio)
          if ((
                editions[verse.object('edition').string('identifier')],
                _audioUrl(verse),
              )
              case (final edition?, final url?))
            {..._reciter(edition), 'audio_url': url},
      ],
    };
  }

  // Explicit pairs keep a reciter's two playback formats under one entry.
  // Distinct styles and readings stay separate.
  static const _fullSurahEditions = {
    'ar.alafasy': 'ar.alafasy-surah',
    'ar.abdulbasitmurattal': 'ar.abdulbasitmurattal-surah',
    'ar.abdulsamad': 'ar.abdulbasitmujawwad',
    'ar.abdullahbasfar': 'ar.abdullahbasfar-surah',
    'ar.hanirifai': 'ar.haniarrifai',
    'ar.hudhaify': 'ar.aliabdurrahmanalhuthaify',
    'ar.ibrahimakhbar': 'ar.ibrahimalakhdar',
    'ar.minshawimujawwad': 'ar.muhammadsiddiqalminshawimujawwad',
    'ar.saoodshuraym': 'ar.saudalshuraim',
  };

  // AlQuran Cloud lists this edition by ayah. MP3Quran has the full surahs.
  static const _fullSurahRecordingDirectories = {
    'ar.abdurrahmaansudais':
        'https://cdn.mp3quran.net/audio/abdulrahman-sudais/r1',
  };

  static String? _fullSurahRecording(String edition, int surah) {
    final directory = _fullSurahRecordingDirectories[edition];
    if (directory == null) return null;
    return '$directory/${surah.toString().padLeft(3, '0')}.mp3';
  }

  Future<List<QuranEditionModel>> _listedEditions() async =>
      _listed(await _editions());

  static List<QuranEditionModel> _listed(List<QuranEditionModel> editions) {
    final ids = editions.map((edition) => edition.identifier).toSet();
    final paired = {
      for (final entry in _fullSurahEditions.entries)
        if (ids.contains(entry.key)) entry.value,
      if (ids.contains('ar.alafasy-surah')) 'ar.misharyrashidalafasy',
    };
    return [
      for (final edition in editions)
        if (edition.identifier == DefaultQuranEditions.reciterId) edition,
      for (final edition in editions)
        if (edition.identifier != DefaultQuranEditions.reciterId &&
            !paired.contains(edition.identifier))
          edition,
    ];
  }

  Future<List<QuranEditionModel>> _editions() =>
      _audioCatalog ??= _loadEditions();

  Future<List<QuranEditionModel>> _loadEditions() async {
    try {
      final editions = await _cloud.getEditions(format: 'audio');
      final arabic = [
        for (final edition in editions)
          if (edition.language == 'ar' &&
              !edition.identifier.endsWith('-2') &&
              edition.name != edition.identifier)
            edition,
      ];
      if (arabic.isEmpty) throw const FormatException('No Arabic audio');
      final ids = <int>{};
      for (final edition in arabic) {
        if (!ids.add(_reciterId(edition.identifier))) {
          throw const FormatException('Duplicate reciter IDs');
        }
      }
      return arabic;
    } catch (_) {
      _audioCatalog = null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _division(
    String type,
    int number,
    int max,
    String edition,
  ) async {
    _checkRange(number, max);
    final data = await _cloud.divisionData(type, number, edition);
    _checkEdition(data, edition);
    return data;
  }

  static List<Map<String, dynamic>> _verses(Map<String, dynamic> data) {
    final verses = data.objects('ayahs');
    if (verses.isEmpty) throw const FormatException('Missing ayahs');
    return verses;
  }

  static void _checkEdition(Map<String, dynamic> data, String edition) {
    if (data.object('edition').string('identifier') != edition) {
      throw const FormatException('Unexpected Quran edition');
    }
  }

  static String _textEdition(String script) =>
      script == 'tajweed' ? 'quran-tajweed' : 'quran-uthmani';

  static String _reference(int surah, int ayah) {
    _checkRange(surah, 114);
    _checkRange(ayah, 286);
    return '$surah:$ayah';
  }

  static void _checkRange(int number, int max) {
    RangeError.checkValueInInterval(number, 1, max);
  }

  static Map<String, dynamic> _surahInfo(
    Map<String, dynamic> data, {
    bool separateBasmala = false,
  }) {
    final number = data.integer('number');
    return {
      'number': number,
      'name_arabic': data
          .string('name')
          .replaceFirst(RegExp(r'^سُورَةُ\s+'), ''),
      'name_english': data.string('englishName'),
      'revelation_place': data.string('revelationType'),
      'verses_count': data.integer('numberOfAyahs'),
      'bismillah_pre': separateBasmala && number != 1 && number != 9,
    };
  }

  static Map<String, dynamic> _ayahDetail(Map<String, dynamic> data) => {
    'surah': _surahInfo(data.object('surah')),
    'verse': _verse(data),
  };

  static Map<String, dynamic> _verse(
    Map<String, dynamic> data, {
    Map<String, dynamic>? parent,
  }) {
    final surah = parent ?? data.object('surah');
    final ayah = data.integer('numberInSurah');
    return {
      'verse_key': "${surah.integer('number')}:$ayah",
      'ayah': ayah,
      'page': data.intOrNull('page'),
      'arabic': _markup(data.string('text')),
      'surah_name': surah.string('englishName'),
    };
  }

  static String? _audioUrl(Map<String, dynamic> data) {
    final url = data.stringOrNull('audio');
    final uri = url == null ? null : Uri.tryParse(url);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? url
        : null;
  }

  static Map<String, dynamic> _reciter(QuranEditionModel edition) => {
    'id': _reciterId(edition.identifier),
    'name': edition.englishName,
    'name_arabic': edition.name,
    'style':
        edition.identifier.contains('mujawwad') ||
                edition.identifier == 'ar.abdulsamad'
            ? 'Mujawwad'
            : 'Murattal',
    'ayah_audio_available': edition.type != 'surahbysurah',
    // One file per surah: a surah-by-surah edition, or one paired with it.
    'surah_audio_available':
        edition.type == 'surahbysurah' ||
        _fullSurahEditions.containsKey(edition.identifier) ||
        _fullSurahRecordingDirectories.containsKey(edition.identifier),
    'edition': edition.identifier,
  };

  // Keep Alafasy's original ID and reserve a distinct range for other editions.
  // An edition keeps its ID even if the API reorders or expands its catalog.
  static int _reciterId(String edition) {
    if (edition == 'ar.alafasy') return 1;
    var hash = 0x811c9dc5;
    for (final unit in edition.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x3fffffff;
    }
    return hash + 100;
  }

  static bool _hasBasmala(String text) => _markup(text)
      .replaceAll(RegExp(r'<[^>]+>|[ـً-ٰٟ]'), '')
      .replaceAll('ٱ', 'ا')
      .startsWith('بسم الله الرحمن الرحيم');

  static final _tag = RegExp(r'\[([a-z])(?::\d+)?\[([^\[\]]*)\]');
  static const _rules = {
    'h': 'ham_wasl',
    's': 'slnt',
    'l': 'laam_shams',
    'n': 'madda_normal',
    'p': 'madda_permissible',
    'm': 'madda_necessary',
    'o': 'madda_obligatory',
    'q': 'qalqalah',
    'c': 'ikhfa_shafawi',
    'f': 'ikhfa',
    'w': 'idgham_shafawi',
    'i': 'iqlab',
    'a': 'idgham_ghunnah',
    'u': 'idgham_without_ghunnah',
    'd': 'idgham_mutajanisayn',
    'b': 'idgham_mutaqaribayn',
    'g': 'ghunnah',
  };

  static String _markup(String text) => text.replaceAllMapped(_tag, (match) {
    final rule = _rules[match[1]];
    return rule == null
        ? match[2]!
        : '<tajweed class="$rule">${match[2]}</tajweed>';
  });
}
