import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_scope.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collection.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collections_overview.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_by_number_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_collection_page_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_collections_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_random_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/search_hadiths_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_collection/hadith_collection_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_collections/hadith_collections_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_detail/hadith_detail_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_search/hadith_search_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/random_hadith/random_hadith_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/models/hadith_collection_args.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/models/hadith_detail_args.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/screens/hadith_collection_screen.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/screens/hadith_explorer_detail_screen.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/screens/hadith_explorer_home_screen.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/screens/hadith_search_screen.dart';

import '../hadith_explorer_fakes.dart';

Widget _app(Widget screen) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder:
      (_, _) => MaterialApp(
        theme: AppTheme.lightTheme,
        home: AppPaletteScope(child: screen),
      ),
);

/// A small phone, so tight layouts would overflow here first.
void _useSmallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

const _collections = HadithCollectionsOverview(
  collections: [
    bukhari,
    HadithCollection(
      key: 'tirmidhi',
      name: 'Jami at-Tirmidhi',
      arabicName: 'جامع الترمذي',
      author: 'Imam Tirmidhi',
      reliability: 'Hasan/Sahih',
      totalHadiths: 3926,
    ),
    HadithCollection(
      key: 'dehlawi',
      name: "Shah Waliullah's 40 Hadith",
      arabicName: 'الأربعون لولي الله الدهلوي',
      author: 'Shah Waliullah Dehlawi',
      reliability: 'Various',
      totalHadiths: 40,
    ),
  ],
  totalHadiths: 36108,
  source: 'fawazahmed0/hadith-api',
);

const _decimal = UmmahHadith(
  id: 'tirmidhi-2787.2',
  collection: 'tirmidhi',
  collectionName: 'Jami at-Tirmidhi',
  number: '2787.2',
  english: 'Another chain of narration similar in meaning',
);

void main() {
  late FakeHadithRepo repo;

  setUp(() {
    repo =
        FakeHadithRepo()..collections = const ApiResult.success(_collections);
  });

  tearDown(() => ColorsManager.usePalette(AppPalette.light));

  testWidgets('the home shows the random hadith and the collections', (
    tester,
  ) async {
    _useSmallPhone(tester);
    final collections = HadithCollectionsCubit(
      GetHadithCollectionsUseCase(repo),
    );
    final random = RandomHadithCubit(GetRandomHadithUseCase(repo));
    await collections.load();
    await random.load();

    await tester.pumpWidget(
      _app(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: collections),
            BlocProvider.value(value: random),
          ],
          child: const HadithExplorerHomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('٣٦١٠٨'), findsOneWidget);
    expect(find.text('نص 1'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('جامع الترمذي'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('جامع الترمذي'), findsOneWidget);
  });

  testWidgets('a collection lists its hadiths and jumps to a number', (
    tester,
  ) async {
    _useSmallPhone(tester);
    final cubit = HadithCollectionCubit(GetHadithCollectionPageUseCase(repo));
    await cubit.load('nawawi');

    await tester.pumpWidget(
      _app(
        BlocProvider.value(
          value: cubit,
          child: const HadithCollectionScreen(
            args: HadithCollectionArgs(
              key: 'nawawi',
              name: "Nawawi's 40 Hadith",
              arabicName: 'الأربعون النووية',
              totalHadiths: 42,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('الحديث ١'), findsOneWidget);

    await tester.tap(find.byTooltip('الانتقال إلى حديث برقمه'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('انتقال'));
    await tester.pump();

    expect(find.textContaining('أدخل رقماً صحيحاً'), findsOneWidget);
  });

  testWidgets('a hadith without Arabic text says so', (tester) async {
    _useSmallPhone(tester);
    repo.one = (_, _) => const ApiResult.success(_decimal);
    final cubit = HadithDetailCubit(GetHadithByNumberUseCase(repo));
    await cubit.load('tirmidhi', '2787.2');

    await tester.pumpWidget(
      _app(
        BlocProvider.value(
          value: cubit,
          child: const HadithExplorerDetailScreen(
            args: HadithDetailArgs(collection: 'tirmidhi', number: '2787.2'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('الحديث ٢٧٨٧٫٢'), findsOneWidget);
    expect(find.text('النص العربي غير متوفر لهذا الحديث'), findsOneWidget);
    expect(
      find.text('Another chain of narration similar in meaning'),
      findsOneWidget,
    );
  });

  testWidgets('a number not found keeps the steps either side', (tester) async {
    _useSmallPhone(tester);
    repo.one = (_, _) => const ApiResult.success(null);
    final cubit = HadithDetailCubit(GetHadithByNumberUseCase(repo));
    await cubit.load('bukhari', '5');

    await tester.pumpWidget(
      _app(
        BlocProvider.value(
          value: cubit,
          child: const HadithExplorerDetailScreen(
            args: HadithDetailArgs(collection: 'bukhari', number: '5'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لا يوجد حديث بهذا الرقم'), findsOneWidget);
    expect(find.bySemanticsLabel('الحديث التالي'), findsOneWidget);
  });

  testWidgets('the search lists the results with their count', (tester) async {
    _useSmallPhone(tester);
    final timers = ManualTimers();
    final cubit = HadithSearchCubit(
      SearchHadithsUseCase(repo),
      timer: timers.start,
    );

    await tester.pumpWidget(
      _app(BlocProvider.value(value: cubit, child: const HadithSearchScreen())),
    );
    await tester.pumpAndSettle();
    expect(find.text('ابحث في نصوص الأحاديث'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'prayer');
    timers.fireAll();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('نتيجة واحدة'), findsOneWidget);
    expect(find.text('Text 1'), findsOneWidget);
  });
}
