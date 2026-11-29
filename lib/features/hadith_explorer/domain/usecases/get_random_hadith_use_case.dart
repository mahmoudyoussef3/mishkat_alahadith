import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hadith_collection_keys.dart';
import '../entities/ummah_hadith.dart';
import '../repos/hadith_explorer_repo.dart';

/// A hadith picked at random, from one collection or from all of them.
class GetRandomHadithUseCase {
  final HadithExplorerRepo _repo;

  GetRandomHadithUseCase(this._repo);

  /// From [collection] when given; a key the service does not know fails
  /// without asking it.
  Future<ApiResult<UmmahHadith>> call({String? collection}) async {
    if (collection != null && !HadithCollectionKeys.isKnown(collection)) {
      return const ApiResult.failure(UnexpectedFailure());
    }
    return _repo.getRandomHadith(collection: collection);
  }
}
