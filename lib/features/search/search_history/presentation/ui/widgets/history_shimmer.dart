import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:shimmer/shimmer.dart';

/// Placeholder rows while the search history loads.
class HistoryShimmer extends StatelessWidget {
  const HistoryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Shimmer.fromColors(
        baseColor: palette.shimmerBase,
        highlightColor: palette.shimmerHighlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final width in [180.0, 140.0, 200.0, 120.0, 160.0])
              Padding(
                padding: EdgeInsets.symmetric(vertical: 17.h),
                child: Container(
                  width: width.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: palette.shimmerBase,
                    borderRadius: BorderRadius.circular(7.r),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
