import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_by_number_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_detail/hadith_detail_cubit.dart';

import '../hadith_explorer_fakes.dart';

void main() {
  late FakeHadithRepo repo;
  late HadithDetailCubit cubit;

  setUp(() {
    repo = FakeHadithRepo();
    cubit = HadithDetailCubit(GetHadithByNumberUseCase(repo));
  });

  tearDown(() => cubit.close());

  test('shows the hadith asked for', () async {
    await cubit.load('bukhari', '7');

    final state = cubit.state as HadithDetailLoaded;
    expect(state.hadith.id, 'bukhari-7');
    expect(state.number, '7');
  });

  test('offers the hadiths either side', () async {
    await cubit.load('bukhari', '7');

    expect(cubit.state.previous, 6);
    expect(cubit.state.next, 8);
  });

  test('offers no previous hadith at the first', () async {
    await cubit.load('bukhari', '1');

    expect(cubit.state.previous, isNull);
  });

  test('offers no next hadith past the collection size', () async {
    await cubit.load('nawawi', '42', total: 42);

    expect(cubit.state.next, isNull);
  });

  test('steps from a decimal number by whole numbers', () async {
    await cubit.load('tirmidhi', '2787.2');

    expect(cubit.state.previous, 2787);
    expect(cubit.state.next, 2788);
  });

  test('steps to the next hadith', () async {
    await cubit.load('bukhari', '7');

    await cubit.showNext();

    expect(repo.calls.last, 'hadith:bukhari:8');
    expect((cubit.state as HadithDetailLoaded).number, '8');
  });

  test('steps to the previous hadith', () async {
    await cubit.load('bukhari', '7');

    await cubit.showPrevious();

    expect(repo.calls.last, 'hadith:bukhari:6');
  });

  test('does not step back from the first hadith', () async {
    await cubit.load('bukhari', '1');

    await cubit.showPrevious();

    expect(repo.calls, ['hadith:bukhari:1']);
  });

  test('shows a number the collection lacks as not found', () async {
    repo.one = (_, _) => const ApiResult.success(null);

    await cubit.load('bukhari', '99999');

    expect(cubit.state, isA<HadithDetailNotFound>());
  });

  test('still steps on from a number not found', () async {
    repo.one = (_, _) => const ApiResult.success(null);

    await cubit.load('bukhari', '5');

    expect(cubit.state.next, 6);
  });

  test('shows a failure in Arabic', () async {
    repo.one = (_, _) => const ApiResult.failure(NetworkFailure());

    await cubit.load('bukhari', '7');

    final state = cubit.state as HadithDetailFailure;
    expect(state.message, FailureMessages.noConnection);
  });

  test('asks again on retry', () async {
    repo.one = (_, _) => const ApiResult.failure(NetworkFailure());
    await cubit.load('bukhari', '7');
    repo.one =
        (collection, number) => ApiResult.success(hadith(collection, number));

    await cubit.retry();

    expect(cubit.state, isA<HadithDetailLoaded>());
  });
}
