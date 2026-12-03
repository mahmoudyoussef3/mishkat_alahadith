import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// How a [HomeActionSection] is drawn.
enum HomeSectionTone {
  /// The Quran: a gold-soft card with its title in Amiri. Gold means Quran.
  quran,

  /// Everything else: a plain section title over hairline tiles.
  neutral,
}

/// One area of the app on Home and the ways into it, as a row of
/// [HomeActionTile]s.
class HomeActionSection extends StatelessWidget {
  const HomeActionSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actions,
    this.actionLabel,
    this.onAction,
    this.tone = HomeSectionTone.neutral,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final List<HomeActionTile> actions;
  final HomeSectionTone tone;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    final isQuran = tone == HomeSectionTone.quran;

    final heading = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style:
                      isQuran
                          ? TextStyles.arabicTitle.copyWith(
                            fontSize: 22.sp,
                            color: ColorsManager.goldInk,
                          )
                          : TextStyles.sectionTitle,
                ),
              ),
              Text(
                subtitle,
                style: TextStyles.caption.copyWith(
                  color: ColorsManager.secondaryText,
                ),
              ),
            ],
          ),
        ),
        if (label != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              minimumSize: Size(0, AppSizes.touchTarget.h),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(label),
          ),
      ],
    );

    final tiles = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) SizedBox(width: 8.w),
          actions[i],
        ],
      ],
    );

    if (!isQuran) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [heading, SizedBox(height: 12.h), tiles],
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: ColorsManager.goldSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: ColorsManager.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [heading, SizedBox(height: 12.h), tiles],
      ),
    );
  }
}

/// An icon over a label on a card surface: one way into a
/// [HomeActionSection]. [foreground] colours the icon only.
class HomeActionTile extends StatelessWidget {
  const HomeActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color foreground;

  /// Kept for callers; tiles sit on the card surface in the design system.
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md.r);

    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: ColorsManager.cardBackground,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: ColorsManager.border),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
              child: Column(
                children: [
                  Icon(icon, size: AppSizes.icon.r, color: foreground),
                  SizedBox(height: 8.h),
                  Text(
                    label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.chipLabel,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
