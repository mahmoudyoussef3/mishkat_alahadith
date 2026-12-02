import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/reciter_photo_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/reciter_photo_remote_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/reciter_photos_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../quran_hub_fakes.dart';

const _alafasyTitle = 'مشاري العفاسي';
const _alafasyUrl =
    'https://upload.wikimedia.org/wikipedia/commons/thumb/2/24/a.jpg/480px-a.jpg';

const _noPhoto = HubReciter(
  id: 7,
  name: 'Hani Ar-Rifai',
  nameArabic: 'هاني الرفاعي',
  style: ReciterStyle.murattal,
);

class _FakeRemote extends ReciterPhotoRemoteDataSource {
  _FakeRemote() : super(Dio(), FakeNetworkInfo());

  final List<List<String>> requests = [];
  Map<String, String> answer = {_alafasyTitle: _alafasyUrl};
  Object? error;

  @override
  Future<Map<String, String>> thumbnails(List<String> titles) async {
    requests.add(titles);
    final failure = error;
    if (failure != null) throw failure;
    return answer;
  }
}

void main() {
  group('ReciterPhotoRemoteDataSource.parse', () {
    test('pairs a requested title with its thumbnail', () {
      final body = {
        'query': {
          'pages': {
            '20263': {
              'title': _alafasyTitle,
              'thumbnail': {'source': _alafasyUrl},
            },
          },
        },
      };

      expect(ReciterPhotoRemoteDataSource.parse(body, [_alafasyTitle]), {
        _alafasyTitle: _alafasyUrl,
      });
    });

    test('follows a normalised and then redirected title', () {
      final body = {
        'query': {
          'normalized': [
            {'from': 'ماهر_المعيقلي', 'to': 'ماهر المعيقلي'},
          ],
          'redirects': [
            {'from': 'ماهر المعيقلي', 'to': 'ماهر بن حمد المعيقلي'},
          ],
          'pages': {
            '1': {
              'title': 'ماهر بن حمد المعيقلي',
              'thumbnail': {'source': _alafasyUrl},
            },
          },
        },
      };

      expect(ReciterPhotoRemoteDataSource.parse(body, ['ماهر_المعيقلي']), {
        'ماهر_المعيقلي': _alafasyUrl,
      });
    });

    test('leaves out an article that has no photo', () {
      final body = {
        'query': {
          'pages': {
            '5': {'title': 'هاني الرفاعي'},
          },
        },
      };

      expect(
        ReciterPhotoRemoteDataSource.parse(body, ['هاني الرفاعي']),
        isEmpty,
      );
    });

    test('refuses an address that is not https on wikimedia.org', () {
      for (final url in [
        'http://upload.wikimedia.org/a.jpg',
        'https://evil.example.com/a.jpg',
        'https://wikimedia.org.evil.com/a.jpg',
      ]) {
        final body = {
          'query': {
            'pages': {
              '1': {
                'title': 't',
                'thumbnail': {'source': url},
              },
            },
          },
        };
        expect(
          ReciterPhotoRemoteDataSource.parse(body, ['t']),
          isEmpty,
          reason: url,
        );
      }
    });

    test('throws on an answer that is not a query result', () {
      expect(
        () => ReciterPhotoRemoteDataSource.parse({'error': 'x'}, ['t']),
        throwsFormatException,
      );
    });
  });

  group('ReciterPhotosRepoImpl', () {
    late _FakeRemote remote;
    late DateTime now;

    ReciterPhotosRepoImpl repo() => ReciterPhotosRepoImpl(
      remote,
      ReciterPhotoLocalDataSource(),
      now: () => now,
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      remote = _FakeRemote();
      now = DateTime(2026, 12, 1);
    });

    test(
      'returns photo addresses by reciter id, omitting photo-less ones',
      () async {
        final result = await repo().getPhotoUrls([alafasy, _noPhoto]);

        expect(result, isA<ApiSuccess<Map<int, String>>>());
        expect((result as ApiSuccess<Map<int, String>>).data, {
          alafasy.id: _alafasyUrl,
        });
      },
    );

    test('asks for each article once, in one request', () async {
      await repo().getPhotoUrls([alafasy, _noPhoto]);

      expect(remote.requests, hasLength(1));
      expect(
        remote.requests.single,
        unorderedEquals([_alafasyTitle, 'هاني الرفاعي']),
      );
    });

    test('does not ask again while the kept answer is fresh', () async {
      await repo().getPhotoUrls([alafasy, _noPhoto]);
      now = now.add(const Duration(days: 29));

      final again = await repo().getPhotoUrls([alafasy, _noPhoto]);

      expect(remote.requests, hasLength(1));
      expect((again as ApiSuccess<Map<int, String>>).data, {
        alafasy.id: _alafasyUrl,
      });
    });

    test('asks again once the kept answer is older than a month', () async {
      await repo().getPhotoUrls([alafasy]);
      now = now.add(const Duration(days: 31));

      await repo().getPhotoUrls([alafasy]);

      expect(remote.requests, hasLength(2));
    });

    test('serves the old answer when a refresh fails', () async {
      await repo().getPhotoUrls([alafasy]);
      now = now.add(const Duration(days: 60));
      remote.error = StateError('offline');

      final result = await repo().getPhotoUrls([alafasy]);

      expect((result as ApiSuccess<Map<int, String>>).data, {
        alafasy.id: _alafasyUrl,
      });
    });

    test('fails when nothing is kept and the request fails', () async {
      remote.error = StateError('offline');

      final result = await repo().getPhotoUrls([alafasy]);

      expect(result, isA<ApiFailure<Map<int, String>>>());
      expect((result as ApiFailure<Map<int, String>>).failure, isA<Failure>());
    });

    test('makes no request for a catalogue with no known reciter', () async {
      const stranger = HubReciter(
        id: 99,
        name: 'Somebody New',
        nameArabic: 'شخص جديد',
        style: ReciterStyle.murattal,
      );

      final result = await repo().getPhotoUrls([stranger]);

      expect((result as ApiSuccess<Map<int, String>>).data, isEmpty);
    });
  });
}
