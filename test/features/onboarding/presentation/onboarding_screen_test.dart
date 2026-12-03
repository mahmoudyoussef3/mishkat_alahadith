import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/features/onboarding/domain/repos/onboarding_repo.dart';
import 'package:mishkat_almasabih/features/onboarding/domain/usecases/complete_onboarding_use_case.dart';
import 'package:mishkat_almasabih/features/onboarding/presentation/logic/onboarding_cubit.dart';
import 'package:mishkat_almasabih/features/onboarding/presentation/ui/onboarding_screen.dart';

class _OnboardingRepo implements OnboardingRepo {
  int completions = 0;

  @override
  Future<void> completeOnboarding() async => completions++;

  @override
  Future<bool> isFirstLaunch() async => completions == 0;
}

void main() {
  testWidgets('navigates all three pages on a compact dark layout', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _OnboardingRepo();
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => OnboardingCubit(CompleteOnboardingUseCase(repo)),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(2),
                  disableAnimations: true,
                ),
                child: child!,
              ),
          home: const OnboardingScreen(),
          routes: {
            Routes.loginScreen: (_) => const Scaffold(body: Text('login')),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('القرآن الكريم'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('مكتبة الحديث'), findsOneWidget);

    await tester.tap(find.byTooltip('السابق'));
    await tester.pumpAndSettle();
    expect(find.text('القرآن الكريم'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(280, 0));
    await tester.pumpAndSettle();
    expect(find.text('مكتبة الحديث'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('أدوات المسلم'), findsOneWidget);

    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    expect(find.text('login'), findsOneWidget);
    expect(repo.completions, 1);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('تخطّي'));
    await tester.pumpAndSettle();
    expect(find.text('login'), findsOneWidget);
    expect(repo.completions, 2);
    expect(tester.takeException(), isNull);
  });
}
