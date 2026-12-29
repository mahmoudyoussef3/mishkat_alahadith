import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/mishkat_arch.dart';

/// How a [StateMessage] draws its picture.
enum StateTone {
  /// The icon in a soft indigo circle: informational and "no results".
  neutral,

  /// A white icon on a solid primary circle.
  primary,

  /// The icon in a soft red circle: something failed.
  error,

  /// The mishkat arch in gold, no icon: a list that is empty because
  /// nothing has been added yet.
  niche,
}

/// The one loading-free state view: a picture, a title, a hint and an
/// optional action. Used for empty lists, "no results" and errors on every
/// screen so they read the same everywhere.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.tone = StateTone.neutral,
  });

  /// Error state with a retry action.
  factory StateMessage.error({
    Key? key,
    required String message,
    required VoidCallback onRetry,
  }) => StateMessage(
    key: key,
    icon: Icons.cloud_off_rounded,
    title: 'تعذر التحميل',
    subtitle: message,
    actionLabel: 'إعادة المحاولة',
    actionIcon: Icons.refresh_rounded,
    onAction: onRetry,
    tone: StateTone.error,
  );

  /// An empty collection the reader fills themselves (saved hadiths,
  /// history): the niche, waiting for its lamp.
  factory StateMessage.empty({
    Key? key,
    required String title,
    String? subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) => StateMessage(
    key: key,
    icon: Icons.inbox_outlined,
    title: title,
    subtitle: subtitle,
    actionLabel: actionLabel,
    onAction: onAction,
    tone: StateTone.niche,
  );

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final StateTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final subtitle = this.subtitle;
    final actionLabel = this.actionLabel;
    final actionIcon = this.actionIcon;

    Widget iconBadge(Color background, Color foreground) => Container(
      width: 56.r,
      height: 56.r,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: 26.r, color: foreground),
    );

    final Widget picture = switch (tone) {
      StateTone.niche => MishkatArch(
        color: palette.primaryGold,
        width: 52.r,
        strokeWidth: 1.4,
      ),
      StateTone.neutral => iconBadge(palette.primarySoft, palette.purpleText),
      StateTone.primary => iconBadge(palette.primaryPurple, Colors.white),
      StateTone.error => iconBadge(palette.errorSoft, palette.error),
    };

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          picture,
          SizedBox(height: 16.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyles.titleLarge.copyWith(color: palette.primaryText),
          ),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            SizedBox(height: 4.h),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 280.w),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyles.bodyMedium.copyWith(
                  color: palette.secondaryText,
                ),
              ),
            ),
          ],
          if (actionLabel != null) ...[
            SizedBox(height: 16.h),
            if (tone == StateTone.error)
              FilledButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon ?? Icons.refresh_rounded, size: 20.r),
                label: Text(actionLabel),
              )
            else if (actionIcon != null)
              OutlinedButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon, size: 20.r),
                label: Text(actionLabel),
              )
            else
              OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ],
      ),
    );
  }
}
