import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/features/main_navigation/presentation/logic/main_navigation_cubit.dart';
import 'package:mishkat_almasabih/features/main_navigation/presentation/ui/widgets/main_navigation_bar.dart';

void main() {
  testWidgets('Quran FAB is raised, centered, and selectable in RTL', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var selected = MainTab.home;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            bottomNavigationBar: StatefulBuilder(
              builder:
                  (context, setState) => MainNavigationBar(
                    selected: selected,
                    onSelected: (tab) => setState(() => selected = tab),
                  ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('القران الكريم'), findsOneWidget);
    final quran = find.byType(FloatingActionButton);
    final bar = find.byType(MainNavigationBar);
    expect(tester.getCenter(quran).dx, tester.getCenter(bar).dx);
    expect(
      tester.getTopLeft(quran).dy,
      lessThan(tester.getTopLeft(find.byIcon(Icons.home_rounded)).dy),
    );
    expect(tester.getCenter(find.text('الرئيسية')).dx, greaterThan(160));
    expect(tester.getCenter(find.text('حسابي')).dx, lessThan(160));

    await tester.tap(quran);
    await tester.pumpAndSettle();
    expect(selected, MainTab.quran);
    expect(tester.widget<MainNavigationBar>(bar).selected, MainTab.quran);
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);

    await tester.tap(find.text('المحفوظات'));
    await tester.pumpAndSettle();
    expect(selected, MainTab.saved);
  });
}
