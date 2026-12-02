import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_scope.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/convert_gregorian_to_hijri_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/convert_hijri_to_gregorian_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_hijri_year_overview_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_islamic_events_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_moon_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_today_hijri_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_upcoming_new_moons_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/calendar_home/islamic_calendar_home_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/date_converter/date_converter_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/hijri_months/hijri_months_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/islamic_events/islamic_events_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/moon_phases/moon_phases_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/date_converter_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/hijri_months_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/islamic_calendar_home_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/islamic_events_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/moon_phases_screen.dart';

import '../islamic_calendar_fakes.dart';

Widget _app<C extends Cubit<Object?>>(
  C cubit,
  Widget screen, {
  required Brightness brightness,
}) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder:
      (_, __) => MaterialApp(
        theme:
            brightness == Brightness.dark
                ? AppTheme.darkTheme
                : AppTheme.lightTheme,
        home: AppPaletteScope(
          child: BlocProvider<C>.value(value: cubit, child: screen),
        ),
      ),
);

/// A small phone, so tight layouts would overflow here first.
void _useSmallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  late FakeIslamicCalendarRepo repo;

  setUp(() => repo = FakeIslamicCalendarRepo());
  tearDown(() => ColorsManager.usePalette(AppPalette.light));

  for (final brightness in Brightness.values) {
    testWidgets('the calendar home lays out in ${brightness.name} mode', (
      tester,
    ) async {
      _useSmallPhone(tester);
      final cubit = IslamicCalendarHomeCubit(
        GetTodayHijriUseCase(repo),
        GetMoonUseCase(repo),
        GetIslamicEventsUseCase(repo),
      );
      addTearDown(cubit.close);
      await cubit.load();

      await tester.pumpWidget(
        _app(cubit, const IslamicCalendarHomeScreen(), brightness: brightness),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('١٨'), findsOneWidget);
      expect(find.text('أحدب متناقص'), findsOneWidget);
      expect(find.text('الإسراء والمعراج'), findsOneWidget);
    });
  }

  testWidgets('the converter shows the answer and its cross-check', (
    tester,
  ) async {
    _useSmallPhone(tester);
    final cubit = DateConverterCubit(
      ConvertGregorianToHijriUseCase(repo),
      ConvertHijriToGregorianUseCase(repo),
      now: () => DateTime(2026, 11, 28),
    );
    addTearDown(cubit.close);
    await cubit.load();

    await tester.pumpWidget(
      _app(cubit, const DateConverterScreen(), brightness: Brightness.light),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('التحقق الفلكي'), findsOneWidget);
  });

  testWidgets('the converter says when a Hijri day does not exist', (
    tester,
  ) async {
    _useSmallPhone(tester);
    repo.gregorianFromHijriResult = const ApiResult.failure(invalidDay);
    final cubit = DateConverterCubit(
      ConvertGregorianToHijriUseCase(repo),
      ConvertHijriToGregorianUseCase(repo),
    );
    addTearDown(cubit.close);
    await cubit.selectHijri(year: 1448, month: 6, day: 30);

    await tester.pumpWidget(
      _app(cubit, const DateConverterScreen(), brightness: Brightness.light),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(DateConverterCubit.invalidHijriDayMessage),
      findsOneWidget,
    );
  });

  testWidgets('the months screen lays out the year', (tester) async {
    _useSmallPhone(tester);
    final cubit = HijriMonthsCubit(
      GetTodayHijriUseCase(repo),
      GetHijriYearOverviewUseCase(repo),
    );
    addTearDown(cubit.close);
    await cubit.load();

    await tester.pumpWidget(
      _app(cubit, const HijriMonthsScreen(), brightness: Brightness.dark),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('١٤٤٨ هـ'), findsOneWidget);
    expect(find.text('من الأشهر الحُرُم'), findsOneWidget);

    final previous = find.byTooltip('السنة السابقة');
    final next = find.byTooltip('السنة التالية');
    final previousIcon = find.descendant(
      of: previous,
      matching: find.byIcon(Icons.chevron_left_rounded),
    );
    final nextIcon = find.descendant(
      of: next,
      matching: find.byIcon(Icons.chevron_right_rounded),
    );

    expect(Directionality.of(tester.element(previousIcon)), TextDirection.rtl);
    expect(Directionality.of(tester.element(nextIcon)), TextDirection.rtl);
    expect(
      tester.getCenter(previous).dx,
      greaterThan(tester.getCenter(next).dx),
    );
  });

  testWidgets('the events screen highlights the next event', (tester) async {
    _useSmallPhone(tester);
    final cubit = IslamicEventsCubit(GetIslamicEventsUseCase(repo));
    addTearDown(cubit.close);
    await cubit.load();

    await tester.pumpWidget(
      _app(cubit, const IslamicEventsScreen(), brightness: Brightness.light),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('القادمة · بعد ٣٨ يوماً'), findsOneWidget);
  });

  testWidgets('the moon screen lays out the moon and the new moons', (
    tester,
  ) async {
    _useSmallPhone(tester);
    final cubit = MoonPhasesCubit(
      GetMoonUseCase(repo),
      GetUpcomingNewMoonsUseCase(repo),
      now: () => DateTime(2026, 11, 28),
    );
    addTearDown(cubit.close);
    await cubit.load();

    await tester.pumpWidget(
      _app(cubit, const MoonPhasesScreen(), brightness: Brightness.dark),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('هلال رجب ١٤٤٨ هـ'), findsOneWidget);
  });
}
