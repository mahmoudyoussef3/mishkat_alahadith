import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmering placeholder rows while a list loads.
class UmmahLoadingList extends StatelessWidget {
  const UmmahLoadingList({
    super.key,
    this.count = 6,
    this.itemHeight,
    this.padding,
  });

  final int count;
  final double? itemHeight;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      label: 'جارٍ التحميل',
      child: Shimmer.fromColors(
        baseColor: palette.shimmerBase,
        highlightColor: palette.shimmerHighlight,
        child: Padding(
          padding:
              padding ?? EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
          child: Column(
            children: [
              for (var i = 0; i < count; i++)
                Container(
                  height: itemHeight ?? 72.h,
                  margin: EdgeInsets.only(bottom: AppSpacing.s2.h),
                  decoration: BoxDecoration(
                    color: palette.shimmerBase,
                    borderRadius: BorderRadius.circular(AppRadius.md.r),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// [UmmahLoadingList] as a sliver.
class UmmahLoadingSliver extends StatelessWidget {
  const UmmahLoadingSliver({super.key, this.count = 6, this.itemHeight});

  final int count;
  final double? itemHeight;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: UmmahLoadingList(count: count, itemHeight: itemHeight),
    ),
  );
}

/// A failed load, with a retry, as a sliver filling what is left.
class UmmahErrorSliver extends StatelessWidget {
  const UmmahErrorSliver({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Center(
      child: StateMessage.error(message: message, onRetry: onRetry),
    ),
  );
}

/// Nothing to show, as a sliver filling what is left.
class UmmahEmptySliver extends StatelessWidget {
  const UmmahEmptySliver({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.search_off_rounded,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Center(
      child: StateMessage(icon: icon, title: title, subtitle: subtitle),
    ),
  );
}
