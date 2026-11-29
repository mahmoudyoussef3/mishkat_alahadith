import '../../domain/entities/asma_daily_names.dart';
import '../../domain/entities/asma_name.dart';
import '../../domain/entities/asma_name_detail.dart';
import '../../domain/entities/asma_random_name.dart';
import '../../domain/entities/asma_search_results.dart';
import '../../domain/entities/asma_ul_husna.dart';
import '../models/asma_daily_names_model.dart';
import '../models/asma_name_detail_model.dart';
import '../models/asma_name_model.dart';
import '../models/asma_random_name_model.dart';
import '../models/asma_search_results_model.dart';
import '../models/asma_ul_husna_model.dart';

extension AsmaNameModelMapper on AsmaNameModel {
  AsmaName toEntity() => AsmaName(
    number: number,
    arabic: arabic,
    transliteration: transliteration,
    english: english,
    meaning: meaning,
  );
}

extension AsmaUlHusnaModelMapper on AsmaUlHusnaModel {
  AsmaUlHusna toEntity() => AsmaUlHusna(
    names: [for (final name in names) name.toEntity()],
    arabicTitle: arabicTitle,
    englishTitle: englishTitle,
    description: description,
    hadith: hadith,
  );
}

extension AsmaNameDetailModelMapper on AsmaNameDetailModel {
  AsmaNameDetail toEntity() =>
      AsmaNameDetail(name: name.toEntity(), total: total);
}

extension AsmaRandomNameModelMapper on AsmaRandomNameModel {
  AsmaRandomName toEntity() =>
      AsmaRandomName(name: name.toEntity(), dhikrSuggestion: dhikrSuggestion);
}

extension AsmaSearchResultsModelMapper on AsmaSearchResultsModel {
  AsmaSearchResults toEntity() => AsmaSearchResults(
    query: query,
    names: [for (final name in results) name.toEntity()],
  );
}

extension AsmaDailyNamesModelMapper on AsmaDailyNamesModel {
  AsmaDailyNames toEntity() => AsmaDailyNames(
    day: day,
    names: [for (final name in names) name.toEntity()],
    suggestion: suggestion,
  );
}
