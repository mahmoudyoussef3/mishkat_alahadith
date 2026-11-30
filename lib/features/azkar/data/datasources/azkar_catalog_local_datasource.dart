import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/azkar_category_model.dart';

/// Hisn Al-Muslim as bundled from the Islamic-Pro-azkar-API Arabic data file,
/// decoded once and kept for the life of the app.
class AzkarCatalogLocalDataSource {
  static const String _file = 'assets/azkar/ar.json';

  final AssetBundle _bundle;
  Future<List<AzkarCategoryModel>>? _load;

  AzkarCatalogLocalDataSource({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  /// The chapters, in source order.
  ///
  /// Throws [FormatException] when the file is not a JSON list. A failed load
  /// is forgotten, so the next call tries again.
  Future<List<AzkarCategoryModel>> getCategories() =>
      _load ??= _read().then(
        (categories) => categories,
        onError: (Object error, StackTrace stackTrace) {
          _load = null;
          Error.throwWithStackTrace(error, stackTrace);
        },
      );

  Future<List<AzkarCategoryModel>> _read() async {
    final raw = await _bundle.loadString(_file);
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('The azkar file is not a list');
    }
    return List.unmodifiable([
      for (final entry in decoded)
        if (AzkarCategoryModel.tryFromJson(entry) case final category?)
          category,
    ]);
  }
}
