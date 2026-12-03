import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The app mark above the sign-up title.
class BuildSignupHeader extends StatelessWidget {
  const BuildSignupHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Image.asset(
        'assets/images/app_logo.png',
        width: 48.r,
        height: 48.r,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}
