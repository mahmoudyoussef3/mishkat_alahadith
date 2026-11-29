import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_scope.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_name_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_ul_husna_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_daily_asma_names_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_random_asma_name_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/search_asma_names_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_daily/asma_daily_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_home/asma_home_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_name_detail/asma_name_detail_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_random/asma_random_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_search/asma_search_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/models/asma_name_detail_args.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/screens/asma_name_detail_screen.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/screens/asma_ul_husna_home_screen.dart';

import '../asma_fakes.dart';

Widget _app(Widget screen, Brightness brightness) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder:
      (_, _) => MaterialApp(
        theme:
            brightness == Brightness.dark
                ? AppTheme.darkTheme
                : AppTheme.lightTheme,
        home: AppPaletteScope(child: screen),
      ),
);

void _usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  for (final brightness in Brightness.values) {
    group('in ${brightness.name} mode', () {
      testWidgets('the home shows the name of the moment, today and the grid', (
        tester,
      ) async {
        _usePhoneScreen(tester);
        final repo = FakeAsmaRepo();
        final home = AsmaHomeCubit(GetAsmaUlHusnaUseCase(repo));
        final random = AsmaRandomCubit(GetRandomAsmaNameUseCase(repo));
        // 2 December 2026 is a Wednesday.
        final daily = AsmaDailyCubit(
          GetDailyAsmaNamesUseCase(repo, now: () => DateTime(2026, 12, 2)),
        );
        final search = AsmaSearchCubit(
          SearchAsmaNamesUseCase(repo),
          debounce: Duration.zero,
        );
        for (final cubit in [home, random, daily, search]) {
          addTearDown(cubit.close);
        }
        await home.load();
        await random.load();
        await daily.load();

        await tester.pumpWidget(
          _app(
            MultiBlocProvider(
              providers: [
                BlocProvider.value(value: home),
                BlocProvider.value(value: random),
                BlocProvider.value(value: daily),
                BlocProvider.value(value: search),
              ],
              child: const AsmaUlHusnaHomeScreen(),
            ),
            brightness,
          ),
        );
        await tester.pump();

        expect(find.text('اسم للتأمل'), findsOneWidget);
        expect(find.text('أسماء اليوم · الأربعاء'), findsOneWidget);
        expect(find.text('فضل الأسماء الحسنى'), findsOneWidget);
        await tester.dragUntilVisible(
          find.text('الصَّبُورُ'),
          find.byType(CustomScrollView),
          const Offset(0, -300),
        );
        expect(find.text('الصَّبُورُ'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.enterText(find.byType(TextField), 'الملك');
        await tester.pump();
        await tester.pump();

        expect(find.text('اسم للتأمل'), findsNothing);
        expect(find.text('المَلِكُ'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a name shows large with steps either side', (tester) async {
        _usePhoneScreen(tester);
        final repo = FakeAsmaRepo();
        final cubit = AsmaNameDetailCubit(GetAsmaNameUseCase(repo));
        addTearDown(cubit.close);
        await cubit.load(99);

        await tester.pumpWidget(
          _app(
            BlocProvider.value(
              value: cubit,
              child: const AsmaNameDetailScreen(args: AsmaNameDetailArgs(99)),
            ),
            brightness,
          ),
        );
        await tester.pump();

        expect(find.text('الاسم ٩٩ من ٩٩'), findsOneWidget);
        expect(find.text('Meaning 99'), findsOneWidget);
        await tester.tap(find.byTooltip('الاسم التالي'));
        await tester.pump();
        expect(repo.nameRequests, [99]);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
