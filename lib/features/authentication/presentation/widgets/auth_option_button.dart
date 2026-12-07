import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/auth_styles.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

class AuthOptionButton extends StatelessWidget {
  const AuthOptionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Widget icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size.fromHeight(AppSizes.button.h),
        foregroundColor: ColorsManager.primaryText,
      ),
      icon: IconTheme.merge(
        data: IconThemeData(size: 18.r, color: ColorsManager.secondaryText),
        child: icon,
      ),
      label: Text(label, style: AuthTextStyles.cardLabel),
    );
  }
}
