import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hadith_collection_keys.dart';
import '../entities/hadith_number.dart';
import '../entities/ummah_hadith.dart';
import '../repos/hadith_explorer_repo.dart';

/// One hadith by its number within a collection.
class GetHadithByNumberUseCase {
  final HadithExplorerRepo _repo;

  GetHadithByNumberUseCase(this._repo);

  /// The hadith numbered [number] (`7`, `2787.2`) in [collection]; null
  /// when there is none. A text that is not a hadith number has none, and
  /// is not sent; a collection key the service does not know fails.
  Future<ApiResult<UmmahHadith?>> call({
    required String collection,
    required String number,
  }) async {
    if (!HadithCollectionKeys.isKnown(collection)) {
      return const ApiResult.failure(UnexpectedFailure());
    }
    final parsed = HadithNumber.tryParse(number);
    if (parsed == null) return const ApiResult.success(null);
    return _repo.getHadith(collection: collection, number: parsed.text);
  }
}
