import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import '../../../../domain/entities/ramadan_task_entity.dart';

class ProgressStatsCard extends StatelessWidget {
  final int todayDay;
  final double dailyPercent;
  final double weeklyPercent;
  final double overallPercent;
  final int dailyCompleted;
  final int dailyTotal;
  final List<RamadanTaskEntity> allTasks;
  final String hijriDateString;

  const ProgressStatsCard({
    super.key,
    required this.todayDay,
    required this.dailyPercent,
    required this.weeklyPercent,
    required this.overallPercent,
    required this.dailyCompleted,
    required this.dailyTotal,
    required this.allTasks,
    required this.hijriDateString,
  });

  int get _perfectDays {
    final daily = allTasks.where((t) => t.type == TaskType.daily).toList();
    if (daily.isEmpty) return 0;
    int count = 0;
    for (int d = 1; d <= todayDay; d++) {
      final completed = daily.where((t) => t.completedDays.contains(d)).length;
      if (completed == daily.length) count++;
    }
    return count;
  }

  int get _streak {
    final daily = allTasks.where((t) => t.type == TaskType.daily).toList();
    if (daily.isEmpty) return 0;
    int count = 0;
    for (int d = todayDay; d >= 1; d--) {
      final completed = daily.where((t) => t.completedDays.contains(d)).length;
      if (completed == daily.length) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  int get _totalCompletions {
    final daily = allTasks.where((t) => t.type == TaskType.daily).toList();
    int total = 0;
    for (int d = 1; d <= todayDay; d++) {
      total += daily.where((t) => t.completedDays.contains(d)).length;
    }
    for (final t in allTasks.where((t) => t.type == TaskType.todayOnly)) {
      total += t.completedDays.length;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.s4.w,
              AppSpacing.s4.h,
              AppSpacing.s4.w,
              0,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.insights_rounded,
                  color: palette.secondaryText,
                  size: AppSizes.icon.r,
                ),
                SizedBox(width: AppSpacing.s2.w),
                Text(
                  'إحصائيات رمضان',
                  style: TextStyles.titleLarge.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                const Spacer(),
                AppBadge.tag('يوم ${_toArabicNumerals(todayDay)}'),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.s4.h),

          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s3.w,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ProgressRing(
                  label: 'اليومي',
                  percent: dailyPercent,
                  color: palette.primaryPurple,
                  subtitle: '$dailyCompleted/$dailyTotal',
                ),
                _ProgressRing(
                  label: 'الأسبوعي',
                  percent: weeklyPercent,
                  color: palette.primaryPurple,
                  subtitle: '${(weeklyPercent * 100).toInt()}%',
                ),
                _ProgressRing(
                  label: 'الشهري',
                  percent: overallPercent,
                  color: palette.success,
                  subtitle: '${(overallPercent * 100).toInt()}%',
                ),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.s4.h),

          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s4.w,
            ),
            child: Container(
              padding: EdgeInsetsDirectional.all(AppSpacing.s3.w),
              decoration: AppSurfaces.sunken(palette, radius: AppRadius.md.r),
              child: Row(
                children: [
                  Expanded(
                    child: _StatBadge(
                      icon: Icons.local_fire_department_rounded,
                      iconColor: palette.purpleText,
                      label: 'التوالي',
                      value: '${_toArabicNumerals(_streak)} يوم',
                    ),
                  ),
                  Container(width: 1, height: 36.h, color: palette.border),
                  Expanded(
                    child: _StatBadge(
                      icon: Icons.emoji_events_rounded,
                      iconColor: palette.purpleText,
                      label: 'أيام مثالية',
                      value: _toArabicNumerals(_perfectDays),
                    ),
                  ),
                  Container(width: 1, height: 36.h, color: palette.border),
                  Expanded(
                    child: _StatBadge(
                      icon: Icons.done_all_rounded,
                      iconColor: palette.success,
                      label: 'إنجازات',
                      value: _toArabicNumerals(_totalCompletions),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: AppSpacing.s4.h),
        ],
      ),
    );
  }

  static String _toArabicNumerals(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number
        .toString()
        .split('')
        .map((d) => arabicDigits[int.parse(d)])
        .join();
  }
}

class _ProgressRing extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;
  final String subtitle;

  const _ProgressRing({
    required this.label,
    required this.percent,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final capped = percent.clamp(0.0, 1.0);
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: capped),
          duration: AppMotion.base,
          curve: AppMotion.curve,
          builder: (_, value, __) {
            return SizedBox(
              width: 68.w,
              height: 68.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 68.w,
                    height: 68.w,
                    child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: 5.w,
                      strokeCap: StrokeCap.round,
                      backgroundColor: palette.lightGray,
                      color: color,
                    ),
                  ),
                  Text(
                    '${(value * 100).toInt()}%',
                    style: TextStyles.titleMedium.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        SizedBox(height: AppSpacing.s2.h),
        Text(
          label,
          style: TextStyles.labelLarge.copyWith(color: palette.secondaryText),
        ),
        Text(subtitle, style: TextStyles.caption.copyWith(color: palette.gray)),
      ],
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _StatBadge({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 20.r),
        SizedBox(height: AppSpacing.s1.h),
        Text(
          value,
          style: TextStyles.titleSmall.copyWith(
            color: palette.primaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(label, style: TextStyles.caption.copyWith(color: palette.gray)),
      ],
    );
  }
}
