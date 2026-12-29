import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mishkat_almasabih/core/theming/auth_styles.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

/// The app mark, the screen title and a short line under it.
class LoginScreenHeader extends StatelessWidget {
  const LoginScreenHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/images/app_logo.png',
          width: 48.r,
          height: 48.r,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
        SizedBox(height: AppSpacing.s3.h),
        Semantics(
          header: true,
          child: Text('تسجيل الدخول', style: AuthTextStyles.headerTitle),
        ),
        SizedBox(height: AppSpacing.s2.h),
        Text("أهلاً بك مجددًا في مشكاة", style: AuthTextStyles.headerSubtitle),
      ],
    );
  }
}
