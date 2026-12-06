import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_last_read_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_goals.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/repos/quran_wird_repo.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/get_quran_wird_reminder_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/set_quran_wird_reminder_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/sync_quran_wird_reminder_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/wird_progress_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/logic/quran_wird_reminder_cubit.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/logic/wird_progress_cubit.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/ui/screens/wird_insights_screen.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/ui/widgets/home_wird_card.dart';

import '../../quran/quran_fakes.dart';
import '../wird_fakes.dart';

final _now = DateTime.now();

WirdProgressCubit _cubit(FakeWirdProgressRepo repo) {
  final reading = FakeQuranReadingRepo();
  return WirdProgressCubit(
    GetWirdInsightsUseCase(repo),
    GetLastReadUseCase(reading),
    SaveWirdGoalsUseCase(repo),
    RecordListeningUseCase(repo),
    WatchQuranListeningUseCase(FakeListeningActivityRepo()),
    WatchWirdChangesUseCase(repo),
  );
}

/// A reminder that is off and can be switched on.
class _FakeQuranWirdRepo implements QuranWirdRepo {
  bool enabled = false;

  @override
  Future<ApiResult<bool>> isReminderEnabled() async => ApiResult.success(enabled);

  @override
  Future<ApiResult<void>> setReminderEnabled(bool enabled) async {
    this.enabled = enabled;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<void>> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async => const ApiResult.success(null);

  @override
  Future<ApiResult<void>> cancelReminder() async =>
      const ApiResult.success(null);
}

QuranWirdReminderCubit _reminder() {
  final repo = _FakeQuranWirdRepo();
  return QuranWirdReminderCubit(
    GetQuranWirdReminderEnabledUseCase(repo),
    SetQuranWirdReminderEnabledUseCase(repo, SyncQuranWirdReminderUseCase(repo)),
  );
}

Widget _host(
  WirdProgressCubit cubit,
  Widget child, {
  double scale = 1.0,
  RouteFactory? onGenerateRoute,
}) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder:
      (_, __) => MaterialApp(
        onGenerateRoute: onGenerateRoute,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: cubit),
                BlocProvider(create: (_) => _reminder()),
              ],
              child: Scaffold(body: child),
            ),
          ),
        ),
      ),
);

/// A phone-sized screen, which the layouts are designed for.
void _usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  late FakeWirdProgressRepo repo;
  late WirdProgressCubit cubit;

  setUp(() {
    repo = FakeWirdProgressRepo(
      days: [
        WirdDay(
          date: _now,
          listenedSeconds: 18,
          pagesRead: const [3],
          goals: const WirdGoals(listeningMinutes: 15, readingPages: 2),
        ),
        WirdDay(
          date: WirdDay.shiftDays(WirdDay.dateOnly(_now), 1),
          listenedSeconds: 900,
        ),
      ],
    );
    cubit = _cubit(repo);
  });

  tearDown(() => cubit.close());

  group('HomeWirdCard', () {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('shows today and the streak at text scale $scale', (
        tester,
      ) async {
        _usePhone(tester);
        await cubit.start();

        await tester.pumpWidget(_host(cubit, const SingleChildScrollView(child: HomeWirdCard()), scale: scale));
        await tester.pumpAndSettle();

        expect(find.text('وردك اليوم'), findsOneWidget);
        expect(find.text('٠ / ١٥ دقيقة'), findsOneWidget);
        expect(find.text('١ / ٢ صفحة'), findsOneWidget);
        expect(find.text('يوم'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('draws each goal as a labelled ring, not a bar', (
      tester,
    ) async {
      _usePhone(tester);
      final semantics = tester.ensureSemantics();
      await cubit.start();

      await tester.pumpWidget(
        _host(cubit, const SingleChildScrollView(child: HomeWirdCard())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
      expect(
        find.bySemanticsLabel('الاستماع: ٠ / ١٥ دقيقة، استمع'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('القراءة: ١ / ٢ صفحة، ابدأ القراءة'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('embedded progress keeps all three actions at large text', (
      tester,
    ) async {
      _usePhone(tester);
      tester.view.physicalSize = const Size(320, 680);
      await cubit.start();

      await tester.pumpWidget(
        _host(
          cubit,
          const SingleChildScrollView(child: HomeWirdCard(embedded: true)),
          scale: 2,
          onGenerateRoute:
              (settings) => MaterialPageRoute<void>(
                builder: (_) => Scaffold(body: Text(settings.name!)),
              ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      for (final (label, route) in [
        ('وردك اليوم', Routes.quranWird),
        ('ابدأ القراءة', Routes.mushafReader),
        ('استمع', Routes.quranHub),
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        final destination = find.text(route);
        expect(destination, findsOneWidget);
        Navigator.of(tester.element(destination)).pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('holds its place while loading', (tester) async {
      _usePhone(tester);
      await tester.pumpWidget(_host(cubit, const SingleChildScrollView(child: HomeWirdCard())));

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.label == 'جارٍ التحميل',
        ),
        findsOneWidget,
      );
      expect(find.text('وردك اليوم'), findsNothing);
    });

    testWidgets('offers a retry when the first load fails', (tester) async {
      _usePhone(tester);
      repo.failWith = const UnexpectedFailure('تعذر التحميل');
      await cubit.start();

      await tester.pumpWidget(_host(cubit, const SingleChildScrollView(child: HomeWirdCard())));
      await tester.pumpAndSettle();

      expect(find.text('تعذر التحميل'), findsOneWidget);
      repo.failWith = null;
      await tester.tap(find.text('أعد المحاولة'));
      await tester.pumpAndSettle();

      expect(find.text('وردك اليوم'), findsOneWidget);
    });

    testWidgets('says the wird is done once both goals are met', (
      tester,
    ) async {
      _usePhone(tester);
      repo.days[WirdDay.keyOf(WirdDay.dateOnly(_now))] = WirdDay(
        date: _now,
        listenedSeconds: 900,
        pagesRead: const [1, 2],
        goals: WirdGoals.defaults,
      );
      await cubit.start();

      await tester.pumpWidget(_host(cubit, const SingleChildScrollView(child: HomeWirdCard())));
      await tester.pumpAndSettle();

      expect(find.text('ما شاء الله، أتممت وردك اليوم'), findsOneWidget);
    });
  });

  group('WirdInsightsScreen', () {
    testWidgets('shows today, the stats, the charts and the goals', (
      tester,
    ) async {
      _usePhone(tester);
      await cubit.start();

      await tester.pumpWidget(_host(cubit, const WirdInsightsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('الورد اليومي'), findsOneWidget);
      expect(find.text('٠:١٨'), findsOneWidget);
      expect(find.text('آخر ٧ أيام'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('تذكير الورد'), 300);
      expect(find.text('هدف الاستماع'), findsOneWidget);
      expect(find.text('تذكير الورد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('changes the goals from the sheet', (tester) async {
      _usePhone(tester);
      await cubit.start();
      await tester.pumpWidget(_host(cubit, const WirdInsightsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('تعديل الأهداف'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('٣٠'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ الأهداف'));
      await tester.pumpAndSettle();

      expect(repo.goals.listeningMinutes, 30);
      expect(find.text('تم حفظ أهدافك'), findsOneWidget);
    });
  });
}
