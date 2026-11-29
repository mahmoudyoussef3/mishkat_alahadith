import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_random_islamic_name_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/random_name/random_name_cubit.dart';

import '../names_test_fixtures.dart';

void main() {
  late FakeIslamicNamesRepo repo;
  late RandomNameCubit cubit;
  var next = 0;

  setUp(() {
    next = 0;
    repo =
        FakeIslamicNamesRepo()
          ..onRandom =
              (gender) async => ApiResult.success(
                testName(++next, gender: gender ?? NameGender.male),
              );
    cubit = RandomNameCubit(GetRandomIslamicNameUseCase(repo));
  });

  tearDown(() => cubit.close());

  test('shows a name', () async {
    await cubit.load();

    expect((cubit.state as RandomNameLoaded).name.id, 1);
  });

  test('keeps the name shown while the next loads', () async {
    await cubit.load();
    final states = <RandomNameState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.load();
    await subscription.cancel();

    expect((states.first as RandomNameLoading).previous?.id, 1);
    expect((cubit.state as RandomNameLoaded).name.id, 2);
  });

  test('asks for the gender chosen', () async {
    await cubit.setGender(NameGender.female);

    expect(repo.randomCalls.single, NameGender.female);
    expect(cubit.state.gender, NameGender.female);
  });

  test('does not keep a name of the other gender on screen', () async {
    await cubit.load();
    final states = <RandomNameState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.setGender(NameGender.female);
    await subscription.cancel();

    expect(
      states.whereType<RandomNameLoading>().map((state) => state.previous),
      everyElement(isNull),
    );
  });

  test('shows why a name could not be had', () async {
    repo.onRandom = (_) async => const ApiResult.failure(NetworkFailure());

    await cubit.load();

    expect(
      (cubit.state as RandomNameFailure).message,
      FailureMessages.noConnection,
    );
  });
}
