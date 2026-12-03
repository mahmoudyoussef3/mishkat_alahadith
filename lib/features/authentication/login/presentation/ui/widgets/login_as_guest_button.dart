import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

/// A quiet text action to browse without an account.
class LoginAsGuestButton extends StatelessWidget {
  final VoidCallback onTap;

  const LoginAsGuestButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: Size.fromHeight(AppSizes.button.h),
      ),
      icon: Icon(Icons.person_outline_rounded, size: 20.r),
      label: const Text('الدخول كزائر'),
    );
  }
}
