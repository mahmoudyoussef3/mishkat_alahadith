import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/ummah_api_status.dart';
import '../repos/ummah_api_status_repo.dart';

/// The service's health and limits together, with the usage when an API
/// key is configured. A failed usage read leaves [UmmahApiStatus.usage]
/// null rather than failing the whole status.
class GetUmmahApiStatusUseCase {
  final UmmahApiStatusRepo _repo;

  GetUmmahApiStatusUseCase(this._repo);

  Future<ApiResult<UmmahApiStatus>> call() async {
    final hasKey = _repo.hasApiKey;
    final (health, limits, usage) =
        await (
          _repo.getHealth(),
          _repo.getLimits(),
          hasKey
              ? _repo.getUsage()
              : Future<ApiResult<UmmahApiUsage>?>.value(),
        ).wait;
    return switch ((health, limits)) {
      (ApiSuccess(data: final h), ApiSuccess(data: final l)) =>
        ApiResult.success(
          UmmahApiStatus(
            health: h,
            limits: l,
            hasApiKey: hasKey,
            usage: switch (usage) {
              ApiSuccess(:final data) => data,
              _ => null,
            },
          ),
        ),
      (ApiFailure(:final failure), _) ||
      (_, ApiFailure(:final failure)) => ApiResult.failure(failure),
    };
  }
}
