import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/already_have_account.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/build_signup_header.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/build_welcome_message.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/sign_up_form.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/widgets/signup_bloc_listener.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

/// Create an account: title, the four-field form, the primary button and
/// the way back to signing in.
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsManager.secondaryBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter.w,
              AppSpacing.s8.h,
              AppSpacing.gutter.w,
              AppSpacing.s6.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BuildSignupHeader(),
                SizedBox(height: AppSpacing.s6.h),
                const BuildWelcomeMessage(),
                SizedBox(height: AppSpacing.s8.h),
                const SignupForm(),
                SizedBox(height: AppSpacing.s6.h),
                const SignupBlocListener(),
                SizedBox(height: AppSpacing.s6.h),
                _buildDivider(),
                SizedBox(height: AppSpacing.s4.h),
                const AlreadyHaveAccount(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(height: 1, color: ColorsManager.border)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4.w),
          child: Text('أو', style: TextStyles.caption),
        ),
        Expanded(child: Divider(height: 1, color: ColorsManager.border)),
      ],
    );
  }
}
