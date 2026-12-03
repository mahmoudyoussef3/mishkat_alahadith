import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/auth_styles.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mishkat_almasabih/features/authentication/login/presentation/logic/cubit/login_cubit.dart';

/// Outlined, full-width sign-in with Google.
class LoginWithGoogle extends StatelessWidget {
  const LoginWithGoogle({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        context.read<LoginCubit>().emitGoogleLoginStates();
      },
      style: OutlinedButton.styleFrom(
        minimumSize: Size.fromHeight(AppSizes.button.h),
        foregroundColor: ColorsManager.primaryText,
      ),
      icon: FaIcon(
        FontAwesomeIcons.google,
        size: 18.r,
        color: ColorsManager.secondaryText,
      ),
      label: Text('تسجيل الدخول عبر جوجل', style: AuthTextStyles.cardLabel),
    );
  }
}
