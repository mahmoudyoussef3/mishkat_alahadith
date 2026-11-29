import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/islamic_name.dart';
import '../entities/names_page.dart';

abstract class IslamicNamesRepo {
  /// A page of names; [gender] is [NameGender.male], [NameGender.female] or
  /// null for every name, [origin] null for every origin.
  Future<ApiResult<NamesPage>> getNames({
    NameGender? gender,
    String? origin,
    int page = 1,
    int limit = 40,
  });

  /// Names whose transliteration, Arabic, meaning or note match [query].
  Future<ApiResult<NamesSearchResult>> searchNames(
    String query, {
    int limit = 50,
  });

  /// A name picked at random, of [gender] when given.
  Future<ApiResult<IslamicName>> getRandomName({NameGender? gender});

  /// The name numbered [id] (1–210).
  Future<ApiResult<IslamicName>> getName(int id);
}
