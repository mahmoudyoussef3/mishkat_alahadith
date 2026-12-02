import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/network_info.dart';
import 'package:mishkat_almasabih/core/data/datasources/hadeethenc_datasource.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/datasources/daily_hadith_local_datasource.dart';
import 'package:mishkat_almasabih/core/data/models/new_daily_hadith_model.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/models/daily_hadith_day_model.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/repos/daily_hadith_repo_impl.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/entities/daily_hadith.dart';
import 'package:mishkat_almasabih/features/random_ahadith/data/datasources/custom_api_service.dart';
import 'package:mishkat_almasabih/features/random_ahadith/data/models/random_ahadith_model.dart';

class _FakeRemote implements HadeethEncDataSource {
  Object? error;
  int calls = 0;

  @override
  Future<NewDailyHadithModel> fetchHadith(String id) async {
    calls++;
    if (error != null) throw error!;
    return NewDailyHadithModel(
      id: id,
      hadeeth: 'الطهور شطر الإيمان',
      words_meanings: const [
        DailyHadithWordMeaning(word: 'الطهور', meaning: 'الطهارة'),
      ],
    );
  }
}

class _FakeLocal implements DailyHadithLocalDataSource {
  NewDailyHadithModel? saved;
  List<DailyHadithDayModel> plannedDays = [];
  bool corrupt = false;

  @override
  Future<void> saveHadith(NewDailyHadithModel model) async => saved = model;

  @override
  Future<NewDailyHadithModel?> getHadith() async {
    if (corrupt) throw const FormatException('bad json');
    return saved;
  }

  @override
  Future<List<DailyHadithDayModel>> getPlannedDays() async {
    if (corrupt) throw const FormatException('bad json');
    return plannedDays;
  }

  @override
  Future<void> savePlannedDays(List<DailyHadithDayModel> days) async =>
      plannedDays = days;
}

class _FakeRandomApi implements CustomApiService {
  Object? error;

  @override
  Future<RandomAhadithResponse> getRandomAhadith() async {
    if (error != null) throw error!;
    return RandomAhadithResponse(
      hadiths: [
        RandomHadithModel(hadithId: '1', hadith: 'أول'),
        RandomHadithModel(hadithId: '2', hadith: 'ثان'),
      ],
    );
  }
}

class _OfflineNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => false;
}

void main() {
  late _FakeRemote remote;
  late _FakeLocal local;
  late _FakeRandomApi randomApi;
  late DailyHadithRepoImpl repo;

  setUp(() {
    remote = _FakeRemote();
    local = _FakeLocal();
    randomApi = _FakeRandomApi();
    repo = DailyHadithRepoImpl(remote, local, randomApi);
  });

  test('fetchRandomAhadith maps the selection', () async {
    final result = await repo.fetchRandomAhadith();

    final hadiths = (result as ApiSuccess<List<ExplainedHadith>>).data;
    expect(hadiths.map((h) => h.id), ['1', '2']);
    expect(hadiths.first.hadeeth, 'أول');
  });

  test('fetchRandomAhadith reports a failed request', () async {
    randomApi.error = DioException(
      requestOptions: RequestOptions(path: '/hadith/random'),
      type: DioExceptionType.connectionError,
    );

    final result = await repo.fetchRandomAhadith();

    expect((result as ApiFailure).failure, isA<NetworkFailure>());
  });

  test('planned days are saved and read back', () async {
    final day = DateTime(2026, 12, 1);

    await repo.savePlannedDays([
      DailyHadith(day: day, hadith: const ExplainedHadith(id: '9')),
    ]);
    final result = await repo.getPlannedDays();

    final days = (result as ApiSuccess<List<DailyHadith>>).data;
    expect(days.single.day, day);
    expect(days.single.hadith.id, '9');
  });

  test('unreadable planned days are reported, not thrown', () async {
    local.corrupt = true;

    expect(await repo.getPlannedDays(), isA<ApiFailure<List<DailyHadith>>>());
  });

  test("showAsToday saves the hadith as today's", () async {
    await repo.showAsToday(const ExplainedHadith(id: '3', hadeeth: 'نص'));

    expect(local.saved?.id, '3');
    expect((await repo.getSavedHadith())?.hadeeth, 'نص');
  });

  test('fetchAndSaveHadith saves the hadith and maps word meanings', () async {
    final result = await repo.fetchAndSaveHadith('42');

    final hadith = (result as ApiSuccess<ExplainedHadith>).data;
    expect(hadith.id, '42');
    expect(hadith.wordsMeanings?.single.meaning, 'الطهارة');
    expect(local.saved?.id, '42');
    expect((await repo.getSavedHadith())?.hadeeth, 'الطهور شطر الإيمان');
  });

  test(
    'fetchAndSaveHadith keeps the saved hadith when the fetch fails',
    () async {
      local.saved = const NewDailyHadithModel(id: 'old');
      remote.error = DioException(
        requestOptions: RequestOptions(path: '/hadeeths/one'),
        type: DioExceptionType.connectionError,
      );

      final result = await repo.fetchAndSaveHadith('42');

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
      expect(local.saved?.id, 'old');
    },
  );

  test('getSavedHadith treats an unreadable saved hadith as none', () async {
    local.corrupt = true;

    expect(await repo.getSavedHadith(), isNull);
  });

  test('fails fast with the no-internet message when offline', () async {
    final offlineRepo = DailyHadithRepoImpl(
      remote,
      local,
      randomApi,
      networkInfo: _OfflineNetworkInfo(),
    );

    final result = await offlineRepo.fetchAndSaveHadith('42');

    final failure = (result as ApiFailure).failure;
    expect(failure, isA<NetworkFailure>());
    expect(failure.message, FailureMessages.noConnection);
    expect(remote.calls, 0);
  });
}
