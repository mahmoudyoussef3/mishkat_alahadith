import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:shimmer/shimmer.dart';

/// Loading skeleton in the shape of a hadith card: the number and grade
/// badge at the head, then three lines of matn.
class HadithCardShimmer extends StatelessWidget {
  const HadithCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);

    return Container(
      margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 16.w),
      padding: EdgeInsets.all(20.r),
      decoration: AppSurfaces.card(palette, shadow: false),
      child: Shimmer.fromColors(
        baseColor: palette.shimmerBase,
        highlightColor: palette.shimmerHighlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Bone(width: 36.w, height: 14.h),
                _Bone(width: 64.w, height: 28.h, radius: AppRadius.pill),
              ],
            ),
            SizedBox(height: 12.h),
            _Bone(height: 14.h),
            SizedBox(height: 12.h),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 0.92,
              child: _Bone(height: 14.h),
            ),
            SizedBox(height: 12.h),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 0.6,
              child: _Bone(height: 14.h),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({this.width, required this.height, this.radius = 7});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: AppPaletteOverride.of(context).shimmerBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
