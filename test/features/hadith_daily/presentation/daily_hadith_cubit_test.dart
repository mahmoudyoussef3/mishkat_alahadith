import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/fetch_daily_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/get_saved_daily_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/schedule_daily_hadith_reminders_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/sync_daily_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/presentation/logic/daily_hadith_cubit.dart';

import '../daily_hadith_fakes.dart';

/// Also answers the fixed fallback hadith.
class _Repo extends FakeDailyHadithRepo {
  _Repo({super.failFetch});

  final List<String> fetchedIds = [];

  @override
  Future<ApiResult<ExplainedHadith>> fetchAndSaveHadith(String id) async {
    fetchedIds.add(id);
    return ApiResult.success(hadith('fallback'));
  }
}

class _ServerDown extends _Repo {
  @override
  Future<ApiResult<List<ExplainedHadith>>> fetchRandomAhadith() async =>
      const ApiResult.failure(ServerFailure());
}

DailyHadithCubit _cubitFor(_Repo repo) => DailyHadithCubit(
  GetSavedDailyHadithUseCase(repo),
  FetchDailyHadithUseCase(repo),
  SyncDailyHadithUseCase(
    repo,
    ScheduleDailyHadithRemindersUseCase(
      repo,
      FakeDailyHadithNotificationRepo(enabled: false),
    ),
  ),
);

void main() {
  test("shows today's hadith once the day is synced", () async {
    final cubit = _cubitFor(_Repo());

    await cubit.load();

    expect((cubit.state as DailyHadithSuccess).dailyHadithModel.id, 'a');
  });

  test(
    'with nothing saved and the backend failing, shows the fixed hadith',
    () async {
      final repo = _ServerDown();
      final cubit = _cubitFor(repo);

      await cubit.load();

      expect(repo.fetchedIds, ['65060']);
      expect(
        (cubit.state as DailyHadithSuccess).dailyHadithModel.id,
        'fallback',
      );
    },
  );

  test('offline with nothing saved, says there is no connection', () async {
    final repo = _Repo(failFetch: true);
    final cubit = _cubitFor(repo);

    await cubit.load();

    expect(
      (cubit.state as DailyHadithFailure).errMessage,
      FailureMessages.noConnection,
    );
    expect(repo.fetchedIds, isEmpty);
  });
}
