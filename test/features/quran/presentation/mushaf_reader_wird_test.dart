// ignore_for_file: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_mushaf_settings_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_page_info_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_page_tajweed_counts_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_quran_bookmarks_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_surahs_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/save_last_read_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/save_mushaf_settings_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/toggle_quran_bookmark_use_case.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/mushaf_reader/mushaf_reader_cubit.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/wird_progress_use_cases.dart';

import '../../quran_wird/wird_fakes.dart';
import '../quran_fakes.dart';

const _dwell = Duration(seconds: 8);

/// Which pages the wird has counted today.
List<int> _counted(FakeWirdProgressRepo wird) =>
    wird.days.values.expand((day) => day.pagesRead).toList()..sort();

void main() {
  late FakeWirdProgressRepo wird;
  late FakeQuranReadingRepo reading;

  setUp(() {
    wird = FakeWirdProgressRepo();
    reading = FakeQuranReadingRepo();
  });

  MushafReaderCubit cubit() {
    final quran = FakeQuranRepo();
    return MushafReaderCubit(
      GetMushafSettingsUseCase(reading),
      SaveMushafSettingsUseCase(reading),
      GetSurahsUseCase(quran),
      GetPageInfoUseCase(quran),
      GetPageTajweedCountsUseCase(quran),
      GetQuranBookmarksUseCase(reading),
      ToggleQuranBookmarkUseCase(reading),
      SaveLastReadUseCase(reading),
      recordPageRead: RecordPageReadUseCase(wird),
      pageReadDelay: _dwell,
    );
  }

  test('counts a page once it has stayed open', () {
    fakeAsync((async) {
      final reader = cubit();
      reader.init(initialPage: 5);
      async.flushMicrotasks();

      async.elapse(_dwell + const Duration(seconds: 1));
      async.flushMicrotasks();

      expect(_counted(wird), [5]);
      reader.close();
    });
  });

  test('counts nothing before the page has stayed long enough', () {
    fakeAsync((async) {
      final reader = cubit();
      reader.init(initialPage: 5);
      async.flushMicrotasks();

      async.elapse(_dwell - const Duration(seconds: 1));
      async.flushMicrotasks();

      expect(_counted(wird), isEmpty);
      reader.close();
    });
  });

  test('counts only the page the reader stopped on, not those flipped past', () {
    fakeAsync((async) {
      final reader = cubit();
      reader.init(initialPage: 5);
      async.flushMicrotasks();

      for (final page in [6, 7, 8]) {
        async.elapse(const Duration(seconds: 2));
        reader.onPageChanged(page);
        async.flushMicrotasks();
      }
      async.elapse(_dwell + const Duration(seconds: 1));
      async.flushMicrotasks();

      expect(_counted(wird), [8]);
      reader.close();
    });
  });

  test('counts nothing once the reader is closed', () {
    fakeAsync((async) {
      final reader = cubit();
      reader.init(initialPage: 5);
      async.flushMicrotasks();

      reader.close();
      async.elapse(_dwell * 2);
      async.flushMicrotasks();

      expect(_counted(wird), isEmpty);
    });
  });

  test('records against today', () {
    fakeAsync((async) {
      final reader = cubit();
      reader.init(initialPage: 5);
      async.flushMicrotasks();
      async.elapse(_dwell + const Duration(seconds: 1));
      async.flushMicrotasks();

      expect(wird.days.keys, [WirdDay.keyOf(DateTime.now())]);
      reader.close();
    });
  });
}
