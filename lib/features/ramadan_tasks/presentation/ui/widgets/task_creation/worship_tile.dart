import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class WorshipTile extends StatefulWidget {
  final String title;
  final IconData icon;

  /// Kept for callers; tiles draw in the indigo action roles so every
  /// section reads the same.
  final Color accentColor;
  final VoidCallback onTap;

  const WorshipTile({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<WorshipTile> createState() => _WorshipTileState();
}

class _WorshipTileState extends State<WorshipTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
      reverseDuration: AppMotion.fast,
    );
    _scale = Tween(
      begin: 1.0,
      end: 0.96,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) => _ctrl.forward();

  void _handleTapUp(TapUpDetails _) {
    _ctrl.reverse();
    HapticFeedback.lightImpact();
    widget.onTap();
  }

  void _handleTapCancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: BoxConstraints(minHeight: 56.h),
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s4.w,
            vertical: AppSpacing.s2.h,
          ),
          decoration: BoxDecoration(
            color: palette.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(widget.icon, size: 20.r, color: palette.purpleText),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyles.bodyLarge.copyWith(
                    fontSize: 15.sp,
                    color: palette.primaryText,
                    height: 1.4,
                  ),
                ),
              ),
              Icon(
                Icons.add_circle_outline_rounded,
                size: 20.r,
                color: palette.purpleText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
