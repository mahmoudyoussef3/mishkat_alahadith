import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/azkar/data/datasources/azkar_catalog_local_datasource.dart';

/// Serves asset files straight from the project folder.
class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

/// Serves the strings it is given, counting every read.
class _StringBundle extends AssetBundle {
  final Map<String, String> files;
  int reads = 0;

  _StringBundle(this.files);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    reads++;
    final file = files[key];
    if (file == null) throw StateError('No asset $key');
    return file;
  }

  @override
  Future<ByteData> load(String key) => throw UnimplementedError();

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) => throw UnimplementedError();
}

void main() {
  group('the bundled book', () {
    final source = AzkarCatalogLocalDataSource(bundle: _DiskBundle());

    test('has all 132 chapters', () async {
      final categories = await source.getCategories();

      expect(categories, hasLength(132));
      expect(categories.expand((c) => c.azkar), hasLength(267));
    });

    test('opens with the morning and evening remembrances', () async {
      final first = (await source.getCategories()).first;

      expect(first.id, 27);
      expect(first.audioFile, 'ar_7esn_AlMoslem_by_Doors_028.mp3');
      expect(first.azkar.first.audioFile, '75.mp3');
    });
  });

  test('skips damaged chapters and azkar', () async {
    final source = AzkarCatalogLocalDataSource(
      bundle: _StringBundle({
        'assets/azkar/ar.json':
            '[{"id":1},'
            '{"id":2,"category":"باب","audio":"","array":['
            '{"id":1},{"id":2,"text":"ذكر","count":0}]}]',
      }),
    );

    final categories = await source.getCategories();

    expect(categories.single.id, 2);
    expect(categories.single.audioFile, isNull);
    expect(categories.single.azkar.single.count, 1);
  });

  test('reads the file once', () async {
    final bundle = _StringBundle({'assets/azkar/ar.json': '[]'});
    final source = AzkarCatalogLocalDataSource(bundle: bundle);

    await source.getCategories();
    await source.getCategories();

    expect(bundle.reads, 1);
  });

  test('tries again after a failed read', () async {
    final bundle = _StringBundle({});
    final source = AzkarCatalogLocalDataSource(bundle: bundle);

    await expectLater(source.getCategories(), throwsA(isA<StateError>()));
    bundle.files['assets/azkar/ar.json'] = '[]';

    expect(await source.getCategories(), isEmpty);
  });

  test('rejects a file that is not a list', () async {
    final source = AzkarCatalogLocalDataSource(
      bundle: _StringBundle({'assets/azkar/ar.json': '{}'}),
    );

    expect(source.getCategories(), throwsFormatException);
  });
}
