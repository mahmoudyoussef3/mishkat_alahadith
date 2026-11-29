import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/datasources/hadith_explorer_remote_datasource.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';

void main() {
  late List<RequestOptions> sent;
  late HadithExplorerRemoteDataSource remote;

  setUp(() {
    sent = [];
    final dio =
        Dio()
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                sent.add(options);
                handler.resolve(
                  Response(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'success': true,
                      'data': {'ok': true},
                    },
                  ),
                );
              },
            ),
          );
    remote = HadithExplorerRemoteDataSource(
      UmmahApiClient(dio, FakeNetworkInfo(), apiKey: ''),
    );
  });

  test('asks for the collections', () async {
    await remote.getCollections();

    expect(sent.single.path, '/api/hadith/collections');
  });

  test('leaves the collection out of a random pick from all', () async {
    await remote.getRandom();

    expect(sent.single.path, '/api/hadith/random');
    expect(sent.single.queryParameters, isEmpty);
  });

  test('sends the query, collection and limit of a search', () async {
    await remote.search(query: ' intention ', collection: 'muslim', limit: 50);

    expect(sent.single.path, '/api/hadith/search');
    expect(sent.single.queryParameters, {
      'q': 'intention',
      'collection': 'muslim',
      'limit': 50,
    });
  });

  test('sends the page and limit of a collection', () async {
    await remote.getCollectionPage(collection: 'nawawi', page: 2, limit: 30);

    expect(sent.single.path, '/api/hadith/nawawi');
    expect(sent.single.queryParameters, {'page': 2, 'limit': 30});
  });

  test('asks for a decimal hadith number', () async {
    await remote.getHadith(collection: 'tirmidhi', number: '2787.2');

    expect(sent.single.path, '/api/hadith/tirmidhi/2787.2');
  });

  test('refuses an unknown collection without asking', () async {
    await expectLater(remote.getRandom(collection: 'foo'), throwsArgumentError);
    expect(sent, isEmpty);
  });

  test('refuses a blank search without asking', () async {
    await expectLater(remote.search(query: '  '), throwsArgumentError);
    expect(sent, isEmpty);
  });

  test('refuses a search limit above 100', () async {
    await expectLater(
      remote.search(query: 'prayer', limit: 101),
      throwsA(isA<RangeError>()),
    );
  });

  test('refuses page 0', () async {
    await expectLater(
      remote.getCollectionPage(collection: 'nawawi', page: 0, limit: 30),
      throwsA(isA<RangeError>()),
    );
  });

  test('refuses a number that is not a hadith number', () async {
    await expectLater(
      remote.getHadith(collection: 'bukhari', number: '../x'),
      throwsArgumentError,
    );
    expect(sent, isEmpty);
  });
}
