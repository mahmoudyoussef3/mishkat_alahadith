import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_quran_section.dart';

void main() {
  for (final palette in [AppPalette.light, AppPalette.dark]) {
    testWidgets('Quran links fit narrow RTL layouts in ${palette.brightness}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder:
              (_, _) => MaterialApp(
                onGenerateRoute:
                    (settings) => MaterialPageRoute<void>(
                      builder: (_) => Scaffold(body: Text(settings.name!)),
                    ),
                home: MediaQuery.withClampedTextScaling(
                  minScaleFactor: 2,
                  maxScaleFactor: 2,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: AppPaletteOverride(
                      palette: palette,
                      child: const Scaffold(
                        body: Padding(
                          padding: EdgeInsets.all(16),
                          child: HomeQuranSection(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('مصحف المدينة · حفص عن عاصم'), findsOneWidget);
      for (final (label, route) in [
        ('المصحف الكامل', Routes.quranScreen),
        ('القرّاء', Routes.quranHubReciters),
        ('بحث الآيات', Routes.quranSearch),
        ('التجويد', Routes.tajweedGuide),
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text(route), findsOneWidget);
        Navigator.of(tester.element(find.text(route))).pop();
        await tester.pumpAndSettle();
      }
    });
  }
}
