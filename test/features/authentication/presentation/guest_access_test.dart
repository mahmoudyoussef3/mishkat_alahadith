import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/authentication/login/domain/repos/login_repo.dart';
import 'package:mishkat_almasabih/features/authentication/login/domain/usecases/google_login_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/login/domain/usecases/login_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/login/presentation/logic/cubit/login_cubit.dart';
import 'package:mishkat_almasabih/features/authentication/login/presentation/ui/screens/login_screen.dart';
import 'package:mishkat_almasabih/features/authentication/login/presentation/ui/widgets/login_with_google.dart';
import 'package:mishkat_almasabih/features/authentication/presentation/widgets/login_as_guest_button.dart';
import 'package:mishkat_almasabih/features/authentication/signup/domain/repos/signup_repo.dart';
import 'package:mishkat_almasabih/features/authentication/signup/domain/usecases/signup_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/logic/signup_cubit.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/screens/signup_screen.dart';

class _UnusedAuthRepo extends Fake implements LoginRepo, SignupRepo {}

void main() {
  for (final isSignup in [false, true]) {
    final screenName = isSignup ? 'sign-up' : 'login';
    testWidgets('guest access is visible and works from $screenName', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final repo = _UnusedAuthRepo();
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder:
              (_, _) => MaterialApp(
                home:
                    isSignup
                        ? BlocProvider(
                          create: (_) => SignupCubit(SignupUseCase(repo)),
                          child: const SignupScreen(),
                        )
                        : BlocProvider(
                          create:
                              (_) => LoginCubit(
                                LoginUseCase(repo),
                                GoogleLoginUseCase(repo),
                              ),
                          child: const LoginScreen(),
                        ),
                routes: {
                  Routes.homeScreen:
                      (_) => const Scaffold(body: Text('Guest home')),
                },
              ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('name@example.com'), findsOneWidget);

      final guest = find.byType(LoginAsGuestButton);
      if (!isSignup) {
        expect(
          tester.getTopLeft(guest).dy,
          greaterThanOrEqualTo(
            tester.getBottomLeft(find.byType(LoginWithGoogle)).dy,
          ),
        );
        await tester.ensureVisible(guest);
        await tester.pumpAndSettle();
      }
      expect(guest.hitTestable(), findsOneWidget);

      await tester.tap(guest);
      await tester.pumpAndSettle();
      expect(find.text('Guest home'), findsOneWidget);
      expect(find.byType(LoginAsGuestButton), findsNothing);
    });
  }
}
