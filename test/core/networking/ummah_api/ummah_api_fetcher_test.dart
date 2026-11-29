import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';

import 'ummah_api_test_doubles.dart';

void main() {
  late InMemoryUmmahApiCache cache;
  late DateTime now;
  late UmmahApiFetcher fetcher;
  var requests = 0;

  setUp(() {
    now = DateTime(2026, 11, 28);
    cache = InMemoryUmmahApiCache(now: () => now);
    fetcher = UmmahApiFetcher(cache, now: () => now);
    requests = 0;
  });

  Future<ApiResult<String>> fetch(
    Future<Map<String, dynamic>> Function() request, {
    UmmahCachePolicy policy = UmmahCachePolicy.cacheFirst,
  }) => fetcher.fetch<String>(
    cacheKey: 'k',
    request: () {
      requests++;
      return request();
    },
    parse: (json) => json['v'] as String,
    policy: policy,
    maxAge: const Duration(days: 1),
  );

  test('reads the answer and keeps it', () async {
    final result = await fetch(() async => {'v': 'fresh'});

    expect((result as ApiSuccess<String>).data, 'fresh');
    expect(cache.entries['k']?.data, {'v': 'fresh'});
  });

  test('cache first uses a kept answer younger than the max age', () async {
    await cache.write('k', {'v': 'kept'});

    final result = await fetch(() async => {'v': 'fresh'});

    expect((result as ApiSuccess<String>).data, 'kept');
    expect(requests, 0);
  });

  test('cache first asks again once the kept answer is too old', () async {
    await cache.write('k', {'v': 'kept'});
    now = now.add(const Duration(days: 2));

    final result = await fetch(() async => {'v': 'fresh'});

    expect((result as ApiSuccess<String>).data, 'fresh');
  });

  test('network first asks even with a young kept answer', () async {
    await cache.write('k', {'v': 'kept'});

    final result = await fetch(
      () async => {'v': 'fresh'},
      policy: UmmahCachePolicy.networkFirst,
    );

    expect((result as ApiSuccess<String>).data, 'fresh');
  });

  test('serves a kept answer, however old, when offline', () async {
    await cache.write('k', {'v': 'kept'});
    now = now.add(const Duration(days: 400));

    final result = await fetch(() => throw offlineError());

    expect((result as ApiSuccess<String>).data, 'kept');
  });

  test('passes a refusal on rather than serving a kept answer', () async {
    await cache.write('k', {'v': 'kept'});
    now = now.add(const Duration(days: 2));

    final result = await fetch(() => throw statusError(404));

    expect(
      (result as ApiFailure<String>).failure,
      isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 404),
    );
  });

  test('never keeps an answer it cannot read', () async {
    await cache.write('k', {'v': 'kept'});
    now = now.add(const Duration(days: 2));

    final result = await fetch(() async => {'v': 42});

    expect(result, isA<ApiSuccess<String>>());
    expect((result as ApiSuccess<String>).data, 'kept');
    expect(cache.entries['k']?.data, {'v': 'kept'});
  });

  test('network only never keeps the answer', () async {
    final result = await fetch(
      () async => {'v': 'random'},
      policy: UmmahCachePolicy.networkOnly,
    );

    expect((result as ApiSuccess<String>).data, 'random');
    expect(cache.entries, isEmpty);
  });

  test('offline with nothing kept is a network failure', () async {
    final result = await fetch(() => throw offlineError());

    expect((result as ApiFailure<String>).failure, isA<NetworkFailure>());
  });
}
