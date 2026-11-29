import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_random_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/random_hadith/random_hadith_cubit.dart';

import '../hadith_explorer_fakes.dart';

void main() {
  late FakeHadithRepo repo;
  late RandomHadithCubit cubit;

  setUp(() {
    repo = FakeHadithRepo();
    cubit = RandomHadithCubit(GetRandomHadithUseCase(repo));
  });

  tearDown(() => cubit.close());

  test('picks from all collections at first', () async {
    await cubit.load();

    expect(repo.calls, ['random:null']);
    expect(cubit.state, isA<RandomHadithLoaded>());
  });

  test('picks from the collection chosen', () async {
    await cubit.selectCollection('muslim');

    final state = cubit.state as RandomHadithLoaded;
    expect(state.collection, 'muslim');
    expect(state.hadith.collection, 'muslim');
  });

  test('picks again from the chosen collection on refresh', () async {
    await cubit.selectCollection('nawawi');

    await cubit.load();

    expect(repo.calls, ['random:nawawi', 'random:nawawi']);
  });

  test('does not pick again when the same collection is chosen', () async {
    await cubit.selectCollection('nawawi');

    await cubit.selectCollection('nawawi');

    expect(repo.calls, hasLength(1));
  });

  test('keeps the hadith shown while the next loads', () async {
    await cubit.load();
    final shown = (cubit.state as RandomHadithLoaded).hadith;
    repo.gate = Completer<void>();

    final next = cubit.load();

    expect((cubit.state as RandomHadithLoading).previous, shown);
    repo.gate!.complete();
    await next;
  });

  test('shows a failure in Arabic', () async {
    repo.random = (_) => const ApiResult.failure(ServerFailure());

    await cubit.load();

    final state = cubit.state as RandomHadithFailure;
    expect(state.message, FailureMessages.server);
  });

  test('shows only the latest of overlapping picks', () async {
    repo.gate = Completer<void>();
    final states = <RandomHadithState>[];
    final subscription = cubit.stream.listen(states.add);

    final first = cubit.load();
    final second = cubit.selectCollection('malik');
    repo.gate!.complete();
    await Future.wait([first, second]);
    await settle();

    final loaded = states.whereType<RandomHadithLoaded>();
    expect(loaded.single.collection, 'malik');
    await subscription.cancel();
  });
}
