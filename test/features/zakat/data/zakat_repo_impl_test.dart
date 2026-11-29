import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/zakat/data/datasources/zakat_local_datasource.dart';
import 'package:mishkat_almasabih/features/zakat/data/datasources/zakat_remote_datasource.dart';
import 'package:mishkat_almasabih/features/zakat/data/models/zakat_request_models.dart';
import 'package:mishkat_almasabih/features/zakat/data/repos/zakat_repo_impl.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/agriculture_zakat.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/metal_prices.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/nisab_thresholds.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_calculation_input.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_info.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../zakat_test_fixtures.dart';

/// Answers with [answer], or throws [error]; records what was sent.
class FakeZakatRemote implements ZakatRemoteDataSource {
  Map<String, dynamic> answer = const {};
  Object? error;
  int requests = 0;
  final List<Object?> sent = [];

  Future<Map<String, dynamic>> _reply(Object? call) async {
    requests++;
    sent.add(call);
    final error = this.error;
    if (error != null) throw error;
    return answer;
  }

  @override
  Future<Map<String, dynamic>> getInfo() => _reply('info');

  @override
  Future<Map<String, dynamic>> getPrices({required String currency}) =>
      _reply('prices/$currency');

  @override
  Future<Map<String, dynamic>> getNisab({
    required String currency,
    double? goldPricePerGram,
    double? silverPricePerGram,
  }) => _reply('nisab/$currency/$goldPricePerGram/$silverPricePerGram');

  @override
  Future<Map<String, dynamic>> calculate(
    ZakatCalculationRequestModel request,
  ) => _reply(request.toJson());

  @override
  Future<Map<String, dynamic>> calculateAgriculture(
    AgricultureZakatRequestModel request,
  ) => _reply(request.toJson());
}

class FakeZakatLocal implements ZakatLocalDataSource {
  String? stored;
  bool broken = false;

  @override
  Future<String?> getCurrency() async {
    if (broken) throw StateError('storage unavailable');
    return stored;
  }

  @override
  Future<void> saveCurrency(String code) async {
    if (broken) throw StateError('storage unavailable');
    stored = code;
  }
}

void main() {
  late FakeZakatRemote remote;
  late FakeZakatLocal local;
  late InMemoryUmmahApiCache cache;
  late ZakatRepoImpl repo;

  setUp(() {
    remote = FakeZakatRemote();
    local = FakeZakatLocal();
    cache = InMemoryUmmahApiCache();
    repo = ZakatRepoImpl(remote, local, inMemoryFetcher(cache: cache));
  });

  group('getInfo', () {
    test('reads the guide', () async {
      remote.answer = zakatInfoJson();

      final result = await repo.getInfo();

      expect((result as ApiSuccess<ZakatInfo>).data.hawl, contains('lunar'));
    });

    test('serves the kept guide without asking again', () async {
      remote.answer = zakatInfoJson();
      await repo.getInfo();

      await repo.getInfo();

      expect(remote.requests, 1);
    });
  });

  group('getPrices', () {
    test('asks for the currency given', () async {
      remote.answer = zakatPricesJson();

      final result = await repo.getPrices('EGP');

      expect((result as ApiSuccess<MetalPrices>).data.currency, 'EGP');
      expect(remote.sent.single, 'prices/EGP');
    });

    test('asks again even with prices kept', () async {
      remote.answer = zakatPricesJson();
      await repo.getPrices('EGP');

      await repo.getPrices('EGP');

      expect(remote.requests, 2);
    });

    test('serves the kept prices offline', () async {
      remote.answer = zakatPricesJson();
      await repo.getPrices('EGP');
      remote.error = offlineError();

      final result = await repo.getPrices('EGP');

      expect(
        (result as ApiSuccess<MetalPrices>).data.goldPricePerGram,
        6432.98,
      );
    });

    test('fails offline when no prices were kept', () async {
      remote.error = offlineError();

      final result = await repo.getPrices('EGP');

      expect(
        (result as ApiFailure<MetalPrices>).failure,
        isA<NetworkFailure>(),
      );
    });
  });

  group('getNisab', () {
    test('keeps the nisab of each price override apart', () async {
      remote.answer = zakatNisabJson();

      await repo.getNisab('EGP');
      await repo.getNisab('EGP', goldPricePerGram: 300);

      expect(cache.entries.keys, {
        'zakat/nisab/EGP/g=live/s=live',
        'zakat/nisab/EGP/g=300.0/s=live',
      });
    });

    test('serves the kept nisab offline', () async {
      remote.answer = zakatNisabJson();
      await repo.getNisab('EGP');
      remote.error = offlineError();

      final result = await repo.getNisab('EGP');

      expect(result, isA<ApiSuccess<NisabThresholds>>());
    });
  });

  group('calculate', () {
    test('sends the body built from the input', () async {
      remote.answer = zakatCalculationJson();

      await repo.calculate(
        const ZakatCalculationInput(currency: 'EGP', cash: 1000000),
      );

      expect(remote.sent.single, containsPair('cash', 1000000));
      expect(remote.sent.single, containsPair('currency', 'EGP'));
    });

    test('reads the result', () async {
      remote.answer = zakatCalculationJson();

      final result = await repo.calculate(
        const ZakatCalculationInput(currency: 'EGP', cash: 1000000),
      );

      expect((result as ApiSuccess<ZakatCalculation>).data.zakatDue, 26605.75);
    });

    test('passes a 400 on as a server failure', () async {
      remote.error = statusError(400);

      final result = await repo.calculate(
        const ZakatCalculationInput(currency: 'EGP', cash: 1),
      );

      expect(
        (result as ApiFailure<ZakatCalculation>).failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 400),
      );
    });

    test('never serves a kept result offline', () async {
      remote.answer = zakatCalculationJson();
      const input = ZakatCalculationInput(currency: 'EGP', cash: 1);
      await repo.calculate(input);
      remote.error = offlineError();

      final result = await repo.calculate(input);

      expect(result, isA<ApiFailure<ZakatCalculation>>());
    });
  });

  group('calculateAgriculture', () {
    test('sends the value and water source as the API names them', () async {
      remote.answer = zakatAgricultureJson();

      final result = await repo.calculateAgriculture(
        value: 10000,
        waterSource: WaterSource.irrigation,
      );

      expect((result as ApiSuccess<AgricultureZakat>).data.zakatDue, 1000);
      expect(remote.sent.single, {
        'value': 10000,
        'water_source': 'irrigation',
      });
    });
  });

  group('preferred currency', () {
    test('is the default before one is chosen', () async {
      final result = await repo.getPreferredCurrency();

      expect((result as ApiSuccess<String>).data, 'EGP');
    });

    test('is the one kept', () async {
      local.stored = 'KWD';

      final result = await repo.getPreferredCurrency();

      expect((result as ApiSuccess<String>).data, 'KWD');
    });

    test('is the default when what was kept is not a code', () async {
      local.stored = 'kwd!';

      final result = await repo.getPreferredCurrency();

      expect((result as ApiSuccess<String>).data, 'EGP');
    });

    test('fails when the device storage cannot be read', () async {
      local.broken = true;

      final result = await repo.getPreferredCurrency();

      expect((result as ApiFailure<String>).failure, isA<CacheFailure>());
    });

    test('is kept when saved', () async {
      await repo.savePreferredCurrency('SAR');

      expect(local.stored, 'SAR');
    });
  });
}
