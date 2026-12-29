import 'package:mishkat_almasabih/core/networking/api_result.dart';

enum QuranSearchScope { verseText, tafsir }

abstract interface class QuranSearchHistoryRepo {
  Future<ApiResult<List<String>>> read(QuranSearchScope scope);
  Future<ApiResult<List<String>>> record(QuranSearchScope scope, String query);
  Future<ApiResult<List<String>>> clear(QuranSearchScope scope);
}
