import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name_detail.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_name_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_daily_asma_names_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/search_asma_names_use_case.dart';

import '../asma_fakes.dart';

void main() {
  late FakeAsmaRepo repo;

  setUp(() => repo = FakeAsmaRepo());

  group('SearchAsmaNamesUseCase', () {
    late SearchAsmaNamesUseCase search;

    setUp(() => search = SearchAsmaNamesUseCase(repo));

    test('sends a Latin query to the service, trimmed', () async {
      final result = await search('  mercy ');

      expect((result as ApiSuccess).data.names.single.number, 1);
      expect(repo.searches, ['mercy']);
    });

    test('matches an Arabic name typed without harakat', () async {
      final result = await search('الرحمن');

      expect((result as ApiSuccess).data.names.map((n) => n.number), [1]);
      expect(repo.searches, isEmpty);
    });

    test('matches part of an Arabic name', () async {
      final result = await search('رحي');

      expect((result as ApiSuccess).data.names.map((n) => n.number), [2]);
    });

    test('answers a one-letter query with nothing, asking no one', () async {
      final result = await search('a');

      expect((result as ApiSuccess).data.isEmpty, isTrue);
      expect(repo.searches, isEmpty);
      expect(repo.allCalls, 0);
    });

    test('passes on the failure to load the names for an Arabic query', () async {
      repo.failure = const NetworkFailure();

      final result = await search('الرحمن');

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
    });
  });

  group('GetDailyAsmaNamesUseCase', () {
    test('asks for the names of today, Monday as 1', () async {
      // 30 November 2026 is a Monday.
      final daily = GetDailyAsmaNamesUseCase(
        repo,
        now: () => DateTime(2026, 11, 30),
      );

      await daily();

      expect(repo.dailyRequests, [1]);
    });

    test('asks for Sunday as 7', () async {
      // 29 November 2026 is a Sunday.
      final daily = GetDailyAsmaNamesUseCase(
        repo,
        now: () => DateTime(2026, 11, 29),
      );

      await daily();

      expect(repo.dailyRequests, [7]);
    });
  });

  group('GetAsmaNameUseCase', () {
    test('asks for the name by its number', () async {
      await GetAsmaNameUseCase(repo)(42);

      expect(repo.nameRequests, [42]);
    });

    test('holds a number outside 1–99 to the nearest end', () async {
      final getName = GetAsmaNameUseCase(repo);

      await getName(0);
      await getName(120);

      expect(repo.nameRequests, [1, 99]);
    });
  });

  group('AsmaNameDetail', () {
    test('the first name has nothing before it', () {
      final first = AsmaNameDetail(name: asmaName(1));

      expect(first.hasPrevious, isFalse);
      expect(first.hasNext, isTrue);
    });

    test('the last name has nothing after it', () {
      final last = AsmaNameDetail(name: asmaName(99));

      expect(last.hasPrevious, isTrue);
      expect(last.hasNext, isFalse);
    });
  });
}
