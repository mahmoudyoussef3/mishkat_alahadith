import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hadith_collections_overview.dart';
import '../repos/hadith_explorer_repo.dart';

/// Every hadith collection the service serves, with their sizes.
class GetHadithCollectionsUseCase {
  final HadithExplorerRepo _repo;

  GetHadithCollectionsUseCase(this._repo);

  Future<ApiResult<HadithCollectionsOverview>> call() => _repo.getCollections();
}
