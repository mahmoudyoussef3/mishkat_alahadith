import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_home/asma_home_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_list/dua_list_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_search/hadith_search_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/date_converter/date_converter_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_list/names_list_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/ramadan_timetable/ramadan_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/catalog/quran_hub_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/listen/quran_listen_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_study_cubit.dart';
import 'package:mishkat_almasabih/features/ummah_api_status/presentation/logic/ummah_api_status_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_calculator/zakat_calculator_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every UmmahAPI feature's dependency graph resolves: a missing or
/// mistyped registration fails here rather than when a screen opens.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await setUpGetIt();
  });

  test('resolves a cubit of each UmmahAPI feature', () {
    expect(getIt<QuranListenCubit>(), isNotNull);
    expect(getIt<QuranCatalogCubit>(), isNotNull);
    expect(getIt<AyahStudyCubit>(), isNotNull);
    expect(getIt<UmmahApiStatusCubit>(), isNotNull);
    expect(getIt<HadithSearchCubit>(), isNotNull);
    expect(getIt<DuaListCubit>(), isNotNull);
    expect(getIt<AsmaHomeCubit>(), isNotNull);
    expect(getIt<NamesListCubit>(), isNotNull);
    expect(getIt<ZakatCalculatorCubit>(), isNotNull);
    expect(getIt<DateConverterCubit>(), isNotNull);
    expect(getIt<RamadanTimetableCubit>(), isNotNull);
  });
}
