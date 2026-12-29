import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/mishkat_arch.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder:
          (_, __) => MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(body: Center(child: child)),
            ),
          ),
    ),
  );
}

void main() {
  group('GradeBadge', () {
    for (final grade in HadithGrade.values) {
      testWidgets('shows ${grade.name} as its word and its own icon', (
        tester,
      ) async {
        await _pump(tester, GradeBadge(grade: grade));

        expect(find.text(grade.arabicLabel), findsOneWidget);
        expect(find.byIcon(GradeBadge.iconFor(grade)), findsOneWidget);
      });
    }

    test('gives every grade a different icon', () {
      final icons = HadithGrade.values.map(GradeBadge.iconFor).toSet();
      expect(icons, hasLength(HadithGrade.values.length));
    });

    testWidgets('reads the grade to screen readers', (tester) async {
      await _pump(tester, const GradeBadge(grade: HadithGrade.hasan));

      expect(find.bySemanticsLabel('درجة الحديث: حسن'), findsOneWidget);
    });
  });

  group('StateMessage', () {
    testWidgets('draws the niche, not an icon, for an empty collection', (
      tester,
    ) async {
      await _pump(tester, StateMessage.empty(title: 'لا محفوظات بعد'));

      expect(find.byType(MishkatArch), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsNothing);
    });

    testWidgets('offers retry as the primary action on error', (
      tester,
    ) async {
      var retried = false;
      await _pump(
        tester,
        StateMessage.error(message: 'تحقق من اتصالك', onRetry: () {
          retried = true;
        }),
      );

      expect(find.byType(FilledButton), findsOneWidget);
      await tester.tap(find.text('إعادة المحاولة'));
      expect(retried, isTrue);
    });

    testWidgets('shows the icon for a neutral message', (tester) async {
      await _pump(
        tester,
        const StateMessage(icon: Icons.search_off_rounded, title: 'لا نتائج'),
      );

      expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
      expect(find.byType(MishkatArch), findsNothing);
    });
  });

  group('HeroSurface', () {
    testWidgets('draws the arch only when asked', (tester) async {
      await _pump(tester, const HeroSurface(child: Text('حديث اليوم')));
      expect(find.byType(MishkatArch), findsNothing);

      await _pump(
        tester,
        const HeroSurface(showArch: true, child: Text('حديث اليوم')),
      );
      expect(find.byType(MishkatArch), findsOneWidget);
    });

    testWidgets('fires onTap from its content', (tester) async {
      var tapped = 0;
      await _pump(
        tester,
        HeroSurface(onTap: () => tapped++, child: const Text('العصر')),
      );

      await tester.tap(find.text('العصر'));
      expect(tapped, 1);
    });
  });

  group('AppShadows', () {
    test('card shadows vanish in the dark palette', () {
      expect(AppShadows.card(AppPalette.dark), isEmpty);
      expect(AppShadows.card(AppPalette.light), isNotEmpty);
    });
  });

  group('AppPalette', () {
    test('header surfaces are solid: both gradient stops match', () {
      for (final palette in [AppPalette.light, AppPalette.dark]) {
        expect(palette.headerStart, palette.headerEnd);
        expect(palette.headerStart, palette.heroBackground);
      }
    });

    test('a hasan grade never shares the Quran gold', () {
      for (final palette in [AppPalette.light, AppPalette.dark]) {
        expect(
          palette.gradeAccent(HadithGrade.hasan),
          isNot(palette.primaryGold),
        );
        expect(palette.gradeSoft(HadithGrade.hasan), isNot(palette.goldSoft));
      }
    });
  });
}
