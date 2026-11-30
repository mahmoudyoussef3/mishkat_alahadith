import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_scope.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_category_duas_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_dua_categories_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_dua_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_duas_collection_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_random_dua_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/search_duas_use_case.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_categories/dua_categories_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_detail/dua_detail_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_list/dua_list_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_search/dua_search_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/random_dua/random_dua_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_category_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/screens/dua_category_screen.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/screens/dua_detail_screen.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/screens/dua_search_screen.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/screens/duas_home_screen.dart';

import '../duas_fakes.dart';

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
      testWidgets('the home shows the dua of the moment and the categories', (
        tester,
      ) async {
        _usePhoneScreen(tester);
        final repo = FakeDuasRepo();
        final random = RandomDuaCubit(GetRandomDuaUseCase(repo));
        final categories = DuaCategoriesCubit(GetDuaCategoriesUseCase(repo));
        addTearDown(random.close);
        addTearDown(categories.close);
        await random.load();
        await categories.load();

        await tester.pumpWidget(
          _app(
            MultiBlocProvider(
              providers: [
                BlocProvider.value(value: random),
                BlocProvider.value(value: categories),
              ],
              child: const DuasHomeScreen(),
            ),
            brightness,
          ),
        );
        await tester.pump();

        expect(find.text('دعاء اللحظة'), findsOneWidget);
        expect(find.text('كل الأدعية'), findsOneWidget);
        expect(find.text('أذكار الصباح'), findsWidgets);
        expect(find.text('٣ أدعية'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('every dua shows grouped by category', (tester) async {
        _usePhoneScreen(tester);
        final repo = FakeDuasRepo();
        final cubit = DuaListCubit(
          GetCategoryDuasUseCase(repo),
          GetDuasCollectionUseCase(repo),
        );
        addTearDown(cubit.close);
        await cubit.load(null);

        await tester.pumpWidget(
          _app(
            BlocProvider.value(
              value: cubit,
              child: const DuaCategoryScreen(args: DuaCategoryArgs.all()),
            ),
            brightness,
          ),
        );
        await tester.pump();

        expect(find.text('النوم والاستيقاظ'), findsOneWidget);
        expect(find.text('بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a dua shows its place and counts to done', (tester) async {
        _usePhoneScreen(tester);
        final repo = FakeDuasRepo();
        final cubit = DuaDetailCubit(
          GetDuaUseCase(repo),
          GetCategoryDuasUseCase(repo),
        );
        addTearDown(cubit.close);
        await cubit.load(2);

        await tester.pumpWidget(
          _app(
            BlocProvider.value(value: cubit, child: const DuaDetailScreen()),
            brightness,
          ),
        );
        await tester.pump();

        expect(find.text('الدعاء ٢ من ٣'), findsOneWidget);
        await tester.tap(find.text('اضغط للعدّ'));
        await tester.pump();
        expect(find.text('أتممت الدعاء، تقبّل الله'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a search lists what it found', (tester) async {
        _usePhoneScreen(tester);
        final repo = FakeDuasRepo();
        final cubit = DuaSearchCubit(
          SearchDuasUseCase(repo),
          debounce: Duration.zero,
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          _app(
            BlocProvider.value(value: cubit, child: const DuaSearchScreen()),
            brightness,
          ),
        );
        await tester.enterText(find.byType(TextField), 'أموت');
        await tester.pump();
        await tester.pump();

        expect(find.text('بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
