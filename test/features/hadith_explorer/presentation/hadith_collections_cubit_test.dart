import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_collections_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_collections/hadith_collections_cubit.dart';

import '../hadith_explorer_fakes.dart';

void main() {
  late FakeHadithRepo repo;
  late HadithCollectionsCubit cubit;

  setUp(() {
    repo = FakeHadithRepo();
    cubit = HadithCollectionsCubit(GetHadithCollectionsUseCase(repo));
  });

  tearDown(() => cubit.close());

  test('starts loading', () {
    expect(cubit.state, isA<HadithCollectionsLoading>());
  });

  test('shows the collections once read', () async {
    await cubit.load();

    final state = cubit.state as HadithCollectionsLoaded;
    expect(state.overview.collections.single, bukhari);
  });

  test('shows the failure in Arabic', () async {
    repo.collections = const ApiResult.failure(NetworkFailure());

    await cubit.load();

    final state = cubit.state as HadithCollectionsFailure;
    expect(state.message, FailureMessages.noConnection);
  });

  test('keeps the collections shown while they reload', () async {
    await cubit.load();
    final states = <HadithCollectionsState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.load();
    await settle();

    expect(states, everyElement(isA<HadithCollectionsLoaded>()));
    await subscription.cancel();
  });
}
