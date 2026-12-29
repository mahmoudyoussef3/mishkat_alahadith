import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

class TableCheckboxCell extends StatefulWidget {
  final bool isCompleted;
  final bool enabled;
  final VoidCallback? onToggle;

  const TableCheckboxCell({
    super.key,
    required this.isCompleted,
    this.enabled = true,
    this.onToggle,
  });

  @override
  State<TableCheckboxCell> createState() => _TableCheckboxCellState();
}

class _TableCheckboxCellState extends State<TableCheckboxCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.base);
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.15), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 25),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.enabled || widget.onToggle == null) return;
    HapticFeedback.lightImpact();
    _controller.forward(from: 0);
    widget.onToggle!();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final completed = widget.isCompleted;
    final enabled = widget.enabled;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 48.w,
        height: 48.w,
        child: Center(
          child: AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              );
            },
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.curve,
              width: 26.r,
              height: 26.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    completed
                        ? palette.successSoft
                        : enabled
                        ? palette.cardBackground
                        : palette.lightGray,
                border: Border.all(
                  color:
                      completed
                          ? palette.success
                          : enabled
                          ? palette.mediumGray
                          : palette.lightGray,
                  width: 2,
                ),
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.fast,
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child:
                    completed
                        ? Icon(
                          Icons.check_rounded,
                          key: const ValueKey('check'),
                          size: 16.r,
                          color: palette.success,
                        )
                        : SizedBox.shrink(key: const ValueKey('empty')),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TableEmptyCell extends StatelessWidget {
  const TableEmptyCell({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48.w,
      height: 48.w,
      child: Center(
        child: Container(
          width: 10.w,
          height: 2.h,
          decoration: BoxDecoration(
            color: AppPaletteOverride.of(context).border,
            borderRadius: BorderRadius.circular(1.r),
          ),
        ),
      ),
    );
  }
}
