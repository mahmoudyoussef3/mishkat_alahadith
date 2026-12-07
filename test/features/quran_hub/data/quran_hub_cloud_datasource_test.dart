import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/quran/data/datasources/quran_cloud_remote_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_hub_cloud_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/mappers/quran_hub_mappers.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_reading.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/services/tajweed_markup.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_listen_use_cases.dart';

import '../../quran/data/quran_cloud_http_fakes.dart';

const _surah = {
  'number': 2,
  'name': 'سُورَةُ البَقَرَةِ',
  'englishName': 'Al-Baqara',
  'revelationType': 'Medinan',
  'numberOfAyahs': 286,
};

const _whole =
    'https://quranhub.b-cdn.net/quran/audio/surah/128/ar.alafasy.hafs/2.mp3';

const _catalogPath = '/gw/qh/v1/edition/audio/narrator/quran-hafs';

Map<String, dynamic> _audioEdition(
  String id, {
  bool verses = true,
  bool whole = false,
}) => {
  ...edition(
    '$id.hafs',
    format: 'audio',
    type: verses ? 'versebyverse' : 'surah',
    name: 'قارئ',
  ),
  'types': [
    if (verses)
      {
        'type': 'versebyverse',
        'bitrates': [128],
      },
    if (whole)
      {
        'type': 'surah',
        'bitrates': [128],
      },
  ],
};

void main() {
  late FakeQuranCloudAdapter adapter;
  late QuranHubCloudDataSource remote;

  setUp(() {
    adapter = FakeQuranCloudAdapter(
      (request) => throw StateError(request.path),
    );
    remote = QuranHubCloudDataSource(
      QuranCloudRemoteDataSource(dioOver(adapter)),
    );
  });

  test(
    'converts the cloud tajweed annotations without altering the verse',
    () async {
      adapter.reply =
          (_) => ok({
            ..._surah,
            'name': 'سورة البَقَرَةِ',
            'edition': edition('quran-tajweed', type: 'quran'),
            'ayahs': [
              {'numberInSurah': 1, 'text': 'ا[m[لٓ][m[مٓ]', 'page': 2},
            ],
          });

      final reading = QuranHubParsers.surahReading(
        await remote.surah(2, script: 'tajweed'),
        script: QuranScript.tajweed,
      );

      expect(adapter.requests.single.uri.path, '/v1/surah/2/quran-tajweed');
      expect(reading.surah.nameArabic, 'البَقَرَةِ');
      expect(reading.surah.bismillahPre, isTrue);
      final runs = TajweedMarkup.parseVerse(reading.verses.single.arabic);
      expect(runs.map((run) => run.text).join(), 'الٓمٓ');
      expect(runs.map((run) => TajweedMarkup.familyOf(run.rule)), [
        TajweedFamily.none,
        TajweedFamily.madd,
        TajweedFamily.madd,
      ]);
    },
  );

  test(
    'keeps the basmala in the text when the edition already includes it',
    () async {
      adapter.reply =
          (_) => ok({
            ..._surah,
            'edition': edition('quran-uthmani', type: 'quran'),
            'ayahs': [
              {
                'numberInSurah': 1,
                'text': 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ الٓمٓ',
                'page': 2,
              },
            ],
          });
      final reading = QuranHubParsers.surahReading(
        await remote.surah(2, script: 'uthmani'),
        script: QuranScript.uthmani,
      );

      expect(reading.surah.bismillahPre, isFalse);
      expect(reading.verses.single.arabic, startsWith('بِسْمِ'));
    },
  );

  test(
    'combines a reciter’s two audio formats under one catalogue entry',
    () async {
      adapter.reply =
          (request) => switch (request.uri.path) {
            _catalogPath => ok([_audioEdition('ar.alafasy', whole: true)]),
            '/gw/qh/v1/surah/2/ar.alafasy.hafs' => ok({
              ..._surah,
              'name': 'سوره البقرة',
              'edition': _audioEdition('ar.alafasy', whole: true),
              'audio': _whole,
              'ayahs': [
                {...audioAyah(8), 'numberInSurah': 1},
              ],
            }),
            _ => throw StateError(request.path),
          };

      final reciter = QuranHubParsers.reciters(await remote.reciters()).single;
      final audio = QuranHubParsers.surahAudio(
        await remote.surahAudio(2, reciterId: reciter.id),
      );

      expect(adapter.requests.first.uri.path, _catalogPath);
      expect(reciter.id, 1);
      expect(audio.fullSurahUrl, _whole);
      final track = ListenTracksOf.build(audio, ListenMode.surah).tracks.single;
      expect(track.surahNameArabic, 'البقرة');
      expect(track.surahTitle, 'سورة البقرة');
      expect(audio.ayahs.single.url, endsWith('/8.mp3'));
    },
  );

  test(
    'uses Qurani.ai ayah recordings for the solo Al-Sudais edition',
    () async {
      const id = 'ar.abdurrahmaansudais';
      adapter.reply =
          (request) => switch (request.uri.path) {
            _catalogPath => ok([_audioEdition(id)]),
            '/gw/qh/v1/surah/3/$id.hafs' => ok({
              ..._surah,
              'number': 3,
              'name': 'آل عمران',
              'englishName': 'Ali Imran',
              'numberOfAyahs': 200,
              'edition': _audioEdition(id),
              'ayahs': [
                {...audioAyah(294), 'numberInSurah': 1},
                {...audioAyah(295), 'numberInSurah': 2},
              ],
            }),
            _ => throw StateError(request.path),
          };

      final reciter = QuranHubParsers.reciters(await remote.reciters()).single;
      final audio = QuranHubParsers.surahAudio(
        await remote.surahAudio(3, reciterId: reciter.id),
      );
      final queue = ListenTracksOf.build(audio, ListenMode.surah);

      expect(audio.fullSurahUrl, isEmpty);
      expect(reciter.supportsSurahAudio, isFalse);
      expect(queue.tracks.map((track) => track.ayah), [1, 2]);
      expect(queue.tracks.map((track) => track.url), [
        endsWith('/294.mp3'),
        endsWith('/295.mp3'),
      ]);
    },
  );

  test(
    'places each surah of the catalogue on its pages of the bundled mushaf',
    () async {
      // The Cloud's surah list names no pages.
      adapter.reply =
          (request) => switch (request.uri.path) {
            '/v1/surah' => ok([
              {
                'number': 19,
                'name': 'سُورَةُ مَرۡيَمَ',
                'englishName': 'Maryam',
                'revelationType': 'Meccan',
                'numberOfAyahs': 98,
              },
            ]),
            _ => throw StateError(request.path),
          };

      final maryam = QuranHubParsers.surahs(await remote.surahs()).single;

      expect(maryam.nameArabic, 'مَرۡيَمَ');
      expect((maryam.startPage, maryam.endPage), (305, 312));
    },
  );

  test('lists the default Minshawi reciter first', () async {
    adapter.reply =
        (_) => ok([
          _audioEdition('ar.alafasy'),
          {..._audioEdition('ar.minshawi'), 'name': 'محمد صديق المنشاوي'},
          _audioEdition('ar.minshawimujawwad'),
        ]);

    final reciters = QuranHubParsers.reciters(await remote.reciters());

    expect(reciters.first.nameArabic, 'محمد صديق المنشاوي');
    expect(reciters.first.id, const ListenPreferences().reciterId);
  });

  test('says which reciters recorded each surah as one file', () async {
    adapter.reply =
        (request) => switch (request.uri.path) {
          _catalogPath => ok([
            _audioEdition('ar.alafasy', whole: true),
            _audioEdition('ar.husary'),
            _audioEdition('ar.wholeonly', whole: true, verses: false),
          ]),
          _ => throw StateError(request.path),
        };

    final reciters = QuranHubParsers.reciters(await remote.reciters());

    expect(
      {for (final r in reciters) r.id: r.supportsSurahAudio},
      {1: true, reciters[1].id: false, reciters[2].id: true},
    );
    expect(reciters.map((r) => r.supportsAyahAudio), [true, true, false]);
  });

  test('requests ayah audio only for verse-by-verse reciters', () async {
    const id = 'ar.alafasy';
    adapter.reply =
        (request) => switch (request.uri.path) {
          _catalogPath => ok([
            _audioEdition(id, whole: true),
            _audioEdition('ar.wholeonly', whole: true, verses: false),
          ]),
          '/gw/qh/v1/ayah/2:1/editions/$id.hafs' => ok({
            ...audioAyah(8),
            'edition': _audioEdition(id),
          }),
          _ => throw StateError(request.path),
        };

    final recordings = QuranHubParsers.ayahRecitations(
      await remote.ayahAudio(2, 1),
    );

    expect(recordings.single.reciterId, 1);
    expect(recordings.single.url, endsWith('/8.mp3'));
  });

  test('loads juz text from the Cloud Uthmani edition', () async {
    adapter.reply =
        (_) => ok({
          'edition': edition('quran-uthmani', type: 'quran'),
          'ayahs': [
            {'surah': _surah, 'numberInSurah': 1, 'text': 'الٓمٓ', 'page': 2},
          ],
        });

    final reading = QuranHubParsers.juz(await remote.juz(1));

    expect(adapter.requests.single.uri.path, '/v1/juz/1/quran-uthmani');
    expect(reading.verses.single.surahNumber, 2);
    expect(reading.verses.single.arabic, 'الٓمٓ');
  });

  test('loads Mushaf pages from the Cloud tajweed edition', () async {
    adapter.reply =
        (_) => ok({
          'edition': edition('quran-tajweed', type: 'quran'),
          'ayahs': [
            {
              'surah': _surah,
              'numberInSurah': 1,
              'text': 'ا[m[لٓمٓ]',
              'page': 2,
            },
          ],
        });

    final reading = QuranHubParsers.page(await remote.page(2));

    expect(adapter.requests.single.uri.path, '/v1/page/2/quran-tajweed');
    expect(reading.page, 2);
    expect(
      TajweedMarkup.parseVerse(
        reading.words.first.tajweedText,
      ).map((run) => run.text).join(),
      'الٓمٓ',
    );
    expect(reading.words.last.kind, 'end');
  });

  test(
    'plays ayah recordings in surah mode when there is no whole file',
    () async {
      adapter.reply =
          (request) => switch (request.uri.path) {
            _catalogPath => ok([_audioEdition('ar.alafasy')]),
            '/gw/qh/v1/surah/2/ar.alafasy.hafs' => ok({
              ..._surah,
              'edition': _audioEdition('ar.alafasy'),
              'ayahs': [
                {...audioAyah(8), 'numberInSurah': 1},
              ],
            }),
            _ => throw StateError(request.path),
          };

      final audio = QuranHubParsers.surahAudio(
        await remote.surahAudio(2, reciterId: 1),
      );
      final queue = ListenTracksOf.build(audio, ListenMode.surah);

      expect(queue.tracks.single.url, endsWith('/8.mp3'));
    },
  );
}
