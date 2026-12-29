import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import '../../../../presentation/widgets/auth_screen_layout.dart';
import '../../../../presentation/widgets/login_as_guest_button.dart';
import '../widgets/don`t_have_account_text.dart';
import '../widgets/email_and_password.dart';
import '../widgets/login_bloc_listener.dart';
import '../widgets/login_screen_header.dart';
import '../widgets/login_with_google.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScreenLayout(
      children: [
        const LoginScreenHeader(),
        SizedBox(height: AppSpacing.s6.h),
        const EmailAndPassword(),
        SizedBox(height: AppSpacing.s4.h),
        const LoginBlocListener(),
        SizedBox(height: AppSpacing.s4.h),
        _buildDivider(),
        SizedBox(height: AppSpacing.s4.h),
        const LoginWithGoogle(),
        SizedBox(height: AppSpacing.s3.h),
        const LoginAsGuestButton(),
        SizedBox(height: AppSpacing.s2.h),
        const DontHaveAccountText(),
      ],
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
