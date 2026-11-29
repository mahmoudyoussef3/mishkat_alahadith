import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_islamic_name_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/name_detail/name_detail_cubit.dart';

import '../names_test_fixtures.dart';

void main() {
  late FakeIslamicNamesRepo repo;
  late NameDetailCubit cubit;

  setUp(() {
    repo =
        FakeIslamicNamesRepo()
          ..onGetName = (id) async => ApiResult.success(testName(id));
    cubit = NameDetailCubit(GetIslamicNameUseCase(repo));
  });

  tearDown(() => cubit.close());

  test('shows the preview while the name loads', () async {
    final states = <NameDetailState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.load(7, preview: testName(7));
    await subscription.cancel();

    expect((states.first as NameDetailLoading).preview?.id, 7);
    expect((cubit.state as NameDetailLoaded).name.id, 7);
  });

  test('shows why the name could not be loaded', () async {
    repo.onGetName = (_) async => const ApiResult.failure(NetworkFailure());

    await cubit.load(7);

    final state = cubit.state as NameDetailFailure;
    expect(state.id, 7);
    expect(state.message, FailureMessages.noConnection);
  });

  test('retries the name that failed', () async {
    repo.onGetName = (_) async => const ApiResult.failure(NetworkFailure());
    await cubit.load(7);
    repo.onGetName = (id) async => ApiResult.success(testName(id));

    await cubit.retry();

    expect(repo.nameCalls, [7, 7]);
    expect(cubit.state, isA<NameDetailLoaded>());
  });
}
