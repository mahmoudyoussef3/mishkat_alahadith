import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_zakat_info_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_guide/zakat_guide_cubit.dart';

import '../zakat_test_fixtures.dart';

void main() {
  late FakeZakatRepo repo;
  late ZakatGuideCubit cubit;

  setUp(() {
    repo =
        FakeZakatRepo()..onInfo = () async => const ApiResult.success(testInfo);
    cubit = ZakatGuideCubit(GetZakatInfoUseCase(repo));
  });

  tearDown(() => cubit.close());

  test('shows the guide', () async {
    await cubit.load();

    expect((cubit.state as ZakatGuideLoaded).info.hawl, 'h');
  });

  test('shows why the guide could not be loaded', () async {
    repo.onInfo = () async => const ApiResult.failure(NetworkFailure());

    await cubit.load();

    expect(
      (cubit.state as ZakatGuideFailure).message,
      FailureMessages.noConnection,
    );
  });
}
