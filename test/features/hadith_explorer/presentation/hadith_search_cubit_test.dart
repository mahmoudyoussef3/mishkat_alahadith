import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_search_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/search_hadiths_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_search/hadith_search_cubit.dart';

import '../hadith_explorer_fakes.dart';

void main() {
  late FakeHadithRepo repo;
  late ManualTimers timers;
  late HadithSearchCubit cubit;

  setUp(() {
    repo = FakeHadithRepo();
    timers = ManualTimers();
    cubit = HadithSearchCubit(SearchHadithsUseCase(repo), timer: timers.start);
  });

  tearDown(() => cubit.close());

  test('starts idle, in all collections', () {
    expect(cubit.state, isA<HadithSearchIdle>());
    expect(cubit.state.collection, isNull);
  });

  test('waits 450 ms after typing', () {
    cubit.queryChanged('prayer');

    expect(timers.started.single.duration, const Duration(milliseconds: 450));
    expect(repo.calls, isEmpty);
  });

  test('searches once typing pauses', () async {
    cubit.queryChanged('prayer');

    timers.fireAll();
    await settle();

    expect(repo.calls, ['search:prayer:null:50']);
    expect(cubit.state, isA<HadithSearchLoaded>());
  });

  test('searches only the last of quick keystrokes', () async {
    cubit.queryChanged('pra');
    cubit.queryChanged('pray');
    cubit.queryChanged('prayer');

    timers.fireAll();
    await settle();

    expect(repo.calls, ['search:prayer:null:50']);
  });

  test('does not search a query shorter than two letters', () {
    cubit.queryChanged('p');

    expect(timers.started, isEmpty);
    expect(cubit.state, isA<HadithSearchIdle>());
  });

  test('goes back to idle when the query is cleared', () async {
    await cubit.submit('prayer');

    cubit.queryChanged('');

    expect(cubit.state, isA<HadithSearchIdle>());
  });

  test('searches at once on submit', () async {
    await cubit.submit('fasting');

    expect(repo.calls, ['search:fasting:null:50']);
  });

  test('cancels the wait on submit', () async {
    cubit.queryChanged('fasting');

    await cubit.submit('fasting');

    expect(timers.active, 0);
  });

  test('shows a search with no matches as empty', () async {
    repo.search =
        (query, collection) =>
            ApiResult.success(HadithSearchResult.empty(query));

    await cubit.submit('zzzzqqq');

    final state = cubit.state as HadithSearchEmpty;
    expect(state.query, 'zzzzqqq');
  });

  test('shows a refused search with its own message', () async {
    repo.search = (_, _) => const ApiResult.failure(ServerFailure('x', 400));

    await cubit.submit('prayer');

    final state = cubit.state as HadithSearchFailure;
    expect(state.message, isNot('x'));
    expect(state.message, contains('كلمات البحث'));
  });

  test('keeps the collection chosen while idle without searching', () async {
    await cubit.selectCollection('nawawi');

    expect(cubit.state, isA<HadithSearchIdle>());
    expect(cubit.state.collection, 'nawawi');
    expect(repo.calls, isEmpty);
  });

  test('searches again in the collection chosen after a search', () async {
    await cubit.submit('prayer');

    await cubit.selectCollection('muslim');

    expect(repo.calls.last, 'search:prayer:muslim:50');
    expect(cubit.state.collection, 'muslim');
  });

  test(
    'searches at once when the collection changes while typing waits',
    () async {
      cubit.queryChanged('prayer');

      await cubit.selectCollection('bukhari');

      expect(repo.calls, ['search:prayer:bukhari:50']);
      expect(timers.active, 0);
    },
  );

  test('searches in the collection chosen before typing', () async {
    await cubit.selectCollection('qudsi');

    await cubit.submit('mercy');

    expect(repo.calls, ['search:mercy:qudsi:50']);
  });

  test('cancels the wait when closed', () async {
    cubit.queryChanged('prayer');

    await cubit.close();

    expect(timers.active, 0);
  });

  test('drops a search that ends after the query was cleared', () async {
    cubit.queryChanged('prayer');
    timers.fireAll();

    cubit.queryChanged('');
    await settle();

    expect(cubit.state, isA<HadithSearchIdle>());
  });
}
