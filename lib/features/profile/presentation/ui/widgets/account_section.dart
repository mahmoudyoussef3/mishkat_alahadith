import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/settings_group.dart';
import 'package:mishkat_almasabih/features/authentication/session/presentation/ui/sign_out_dialog.dart';

/// About and feedback, then, when signed in, signing out as an outlined
/// button in the error colour.
class AccountSection extends StatelessWidget {
  const AccountSection({super.key, required this.isSignedIn});

  final bool isSignedIn;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroup(
          title: 'التطبيق',
          children: [
            SettingsTile(
              iconBackground: palette.primaryPurple,
              iconColor: Colors.white,
              icon: Icons.info_outline_rounded,
              title: 'عن التطبيق',
              onTap: () => context.pushNamed(Routes.aboutUs),
            ),
            SettingsTile(
              iconBackground: palette.primaryPurple,
              iconColor: Colors.white,
              icon: Icons.rate_review_outlined,
              title: 'أرسل اقتراحاً',
              subtitle: 'ساعدنا في تحسين مشكاة',
              onTap: () => context.pushNamed(Routes.usersSuggestions),
            ),
          ],
        ),
        if (isSignedIn) ...[
          SizedBox(height: AppSpacing.s5.h),
          OutlinedButton.icon(
            onPressed: () => confirmSignOut(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.error,
              minimumSize: Size.fromHeight(AppSizes.button.h),
            ),
            icon: Icon(Icons.logout_rounded, size: 20.r),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ],
    );
  }
}
