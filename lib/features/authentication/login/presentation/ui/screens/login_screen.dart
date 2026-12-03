import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/authentication/login/presentation/ui/widgets/login_as_guest_button.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import '../widgets/don`t_have_account_text.dart';
import '../widgets/email_and_password.dart';
import '../widgets/login_bloc_listener.dart';
import '../widgets/login_screen_header.dart';
import '../widgets/login_with_google.dart';

/// Sign in: title, the email and password form, the primary button, then
/// the other ways in and the way to create an account.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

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
                const LoginScreenHeader(),
                SizedBox(height: AppSpacing.s8.h),
                const EmailAndPassword(),
                SizedBox(height: AppSpacing.s6.h),
                const LoginBlocListener(),
                SizedBox(height: AppSpacing.s6.h),
                _buildDivider(),
                SizedBox(height: AppSpacing.s6.h),
                const LoginWithGoogle(),
                SizedBox(height: AppSpacing.s2.h),
                LoginAsGuestButton(
                  onTap: () {
                    context.pushNamedAndRemoveUntil(
                      Routes.homeScreen,
                      predicate: (route) => false,
                    );
                  },
                ),
                SizedBox(height: AppSpacing.s4.h),
                const DontHaveAccountText(),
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
