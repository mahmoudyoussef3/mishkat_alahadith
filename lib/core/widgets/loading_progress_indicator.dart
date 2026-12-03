import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

/// The app's one spinner: a thin indigo ring, centred. Lists and cards
/// show skeletons instead; this is for blocking waits such as sign-in.
Widget loadingProgressIndicator({Color? color, double size = 32.0}) {
  return Center(
    child: SizedBox.square(
      dimension: size.r,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        strokeCap: StrokeCap.round,
        color: color ?? ColorsManager.primaryPurple,
      ),
    ),
  );
}
