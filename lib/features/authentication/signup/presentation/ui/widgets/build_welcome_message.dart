import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/auth_styles.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

/// The sign-up screen title and a short line under it.
class BuildWelcomeMessage extends StatelessWidget {
  const BuildWelcomeMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('انضم إلي مشكاة ', style: AuthTextStyles.headerTitle),
        ),
        SizedBox(height: AppSpacing.s2.h),
        Text(
          'أنشئ حسابك وابدأ رحلتك مع الأحاديث والعلوم الإسلامية',
          style: AuthTextStyles.headerSubtitle,
        ),
      ],
    );
  }
}
