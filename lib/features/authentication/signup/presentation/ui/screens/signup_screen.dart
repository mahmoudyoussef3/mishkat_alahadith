import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/already_have_account.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/build_signup_header.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/build_welcome_message.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/sign_up_form.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/signup_bloc_listener.dart';

import '../../../../presentation/widgets/auth_screen_layout.dart';
import '../../../../presentation/widgets/login_as_guest_button.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScreenLayout(
      children: [
        const BuildSignupHeader(),
        SizedBox(height: AppSpacing.s3.h),
        const BuildWelcomeMessage(),
        SizedBox(height: AppSpacing.s4.h),
        const LoginAsGuestButton(),
        SizedBox(height: AppSpacing.s6.h),
        const SignupForm(),
        SizedBox(height: AppSpacing.s4.h),
        const SignupBlocListener(),
        SizedBox(height: AppSpacing.s2.h),
        const AlreadyHaveAccount(),
      ],
    );
  }
}
