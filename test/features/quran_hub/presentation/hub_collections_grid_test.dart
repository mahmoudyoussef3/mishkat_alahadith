import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/surah_collection.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/collection_reminder_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reminders/collection_reminders_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/models/quran_hub_args.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/home/hub_home_sections.dart';

import '../quran_hub_fakes.dart';

SurahCollection _collection(String id) =>
    SurahCollection(id: id, title: id, subtitle: 'subtitle', surahs: [1]);

Future<void> _pump(
  WidgetTester tester,
  List<SurahCollection> collections, {
  RouteFactory? onGenerateRoute,
  FakeCollectionReminderRepo? reminders,
}) async {
  final repo = reminders ?? FakeCollectionReminderRepo();
  final cubit = CollectionRemindersCubit(
    GetCollectionRemindersEnabledUseCase(repo),
    SetCollectionRemindersEnabledUseCase(
      repo,
      SyncCollectionRemindersUseCase(repo),
    ),
  );
  addTearDown(cubit.close);
  await cubit.load();
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder:
          (_, __) => MaterialApp(
            onGenerateRoute: onGenerateRoute,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: BlocProvider.value(
                  value: cubit,
                  child: SingleChildScrollView(
                    child: HubCollectionsGrid(collections: collections),
                  ),
                ),
              ),
            ),
          ),
    ),
  );
}

/// The tile a collection's title is drawn in.
Finder _tile(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(InkWell));

void main() {
  testWidgets('an odd last collection spans the whole row', (tester) async {
    await _pump(tester, [_collection('a'), _collection('b'), _collection('c')]);

    final half = tester.getSize(_tile('a')).width;
    final last = tester.getSize(_tile('c')).width;

    expect(last, greaterThan(half * 2));
  });

  testWidgets('an even count pairs the collections in one row', (tester) async {
    await _pump(tester, [_collection('a'), _collection('b')]);

    expect(tester.getTopLeft(_tile('b')).dy, tester.getTopLeft(_tile('a')).dy);
  });

  testWidgets('tapping a collection opens it by id', (tester) async {
    Object? arguments;
    await _pump(
      tester,
      [_collection('a'), _collection('b')],
      onGenerateRoute: (settings) {
        if (settings.name == Routes.quranHubCollection) {
          arguments = settings.arguments;
        }
        return MaterialPageRoute(builder: (_) => const SizedBox());
      },
    );

    await tester.tap(_tile('b'));
    await tester.pumpAndSettle();

    expect(arguments, isA<SurahCollectionArgs>());
    expect((arguments! as SurahCollectionArgs).collectionId, 'b');
  });

  testWidgets('offers the reminders while they are off', (tester) async {
    await _pump(tester, [_collection('a')]);

    expect(find.text('ذكّرني'), findsOneWidget);
  });

  testWidgets('offers nothing once the reminders are on', (tester) async {
    await _pump(tester, [
      _collection('a'),
    ], reminders: FakeCollectionReminderRepo(enabled: true));

    expect(find.text('ذكّرني'), findsNothing);
  });

  testWidgets('tapping the offer schedules the reminders', (tester) async {
    final repo = FakeCollectionReminderRepo();
    await _pump(tester, [_collection('a')], reminders: repo);

    await tester.tap(find.text('ذكّرني'));
    await tester.pump();

    expect(repo.enabled, isTrue);
    expect(repo.scheduled, hasLength(1));
    expect(find.text(CollectionRemindersCubit.enabledMessage), findsOneWidget);
    expect(find.text('ذكّرني'), findsNothing);
  });

  testWidgets('no collections draws no section', (tester) async {
    await _pump(tester, const []);

    expect(find.text('مجموعات مختارة'), findsNothing);
  });
}
