import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/notification/notification_toggle/notification_toggle_cubit.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/app_switch.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/section_header.dart';
import 'package:mishkat_almasabih/core/widgets/settings_group.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/wird_insights.dart';
import '../../../domain/usecases/sync_quran_wird_reminder_use_case.dart';
import '../../logic/quran_wird_reminder_cubit.dart';
import '../../logic/wird_progress_cubit.dart';
import '../helpers/wird_labels.dart';
import '../widgets/wird_goals_sheet.dart';
import '../widgets/wird_ring.dart';
import '../widgets/wird_week_chart.dart';

/// The wird in detail: today, streaks, the week, the goals and the daily
/// reminder.
///
/// Expects the app-wide [WirdProgressCubit] and a [QuranWirdReminderCubit]
/// from its route.
class WirdInsightsScreen extends StatelessWidget {
  const WirdInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<WirdProgressCubit, WirdProgressState>(
            builder:
                (context, state) => switch (state) {
                  WirdProgressLoading() => const _Frame(
                    child: SingleChildScrollView(
                      physics: NeverScrollableScrollPhysics(),
                      child: Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: UmmahLoadingList(count: 4, itemHeight: 120),
                      ),
                    ),
                  ),
                  WirdProgressFailed(:final message) => _Frame(
                    child: Center(
                      child: StateMessage(
                        icon: Icons.cloud_off_rounded,
                        title: message,
                        actionLabel: 'أعد المحاولة',
                        actionIcon: Icons.refresh_rounded,
                        onAction: context.read<WirdProgressCubit>().load,
                        tone: StateTone.error,
                      ),
                    ),
                  ),
                  WirdProgressLoaded(:final insights) => _Frame(
                    insights: insights,
                    child: _Content(insights: insights),
                  ),
                },
          ),
        ),
      ),
    );
  }
}

/// The header, with the goals button once there is something to edit, over
/// [child].
class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.insights});

  final Widget child;
  final WirdInsights? insights;

  @override
  Widget build(BuildContext context) {
    final insights = this.insights;
    return Column(
      children: [
        DetailHeader(
          title: 'الورد اليومي',
          subtitle: 'استماعك وقراءتك للقرآن كل يوم',
          actions: [
            if (insights != null)
              AppIconButton(
                tooltip: 'تعديل الأهداف',
                icon: Icons.tune_rounded,
                onPressed: () => _editGoals(context, insights),
              ),
          ],
        ),
        Expanded(child: child),
      ],
    );
  }
}

Future<void> _editGoals(BuildContext context, WirdInsights insights) async {
  final cubit = context.read<WirdProgressCubit>();
  final chosen = await showWirdGoalsSheet(context, current: insights.goals);
  if (chosen == null || chosen == insights.goals) return;
  final error = await cubit.saveGoals(chosen);
  if (!context.mounted) return;
  if (error != null) {
    showErrorSnackbar(context, error);
  } else {
    showInfoSnackbar(context, 'تم حفظ أهدافك');
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.insights});

  final WirdInsights insights;

  @override
  Widget build(BuildContext context) {
    final week = insights.week;
    final dates = [for (final day in week) day.date];

    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
      children: [
        _TodayCard(insights: insights),
        SizedBox(height: 12.h),
        _StatsRow(insights: insights),
        const SectionHeader(
          title: 'آخر ٧ أيام',
          padding: EdgeInsets.fromLTRB(0, 24, 0, 8),
        ),
        WirdWeekChart(
          title: 'الاستماع',
          unit: 'دقيقة',
          dates: dates,
          values: [for (final day in week) day.listenedMinutes],
          goal: insights.goals.listeningMinutes,
          color: AppPaletteOverride.of(context).primaryPurple,
        ),
        SizedBox(height: 12.h),
        WirdWeekChart(
          title: 'القراءة',
          unit: 'صفحة',
          dates: dates,
          values: [for (final day in week) day.pagesRead],
          goal: insights.goals.readingPages,
          color: AppPaletteOverride.of(context).primaryPurple,
        ),
        SizedBox(height: 24.h),
        _GoalsAndReminder(insights: insights),
        if (insights.totalDaysKept > 0) ...[
          SizedBox(height: 16.h),
          Center(
            child: Text(
              'حافظت على وردك ${arabicCount(insights.totalDaysKept, ArabicNoun.day)} حتى الآن',
              style: TextStyles.caption.copyWith(
                color: AppPaletteOverride.of(context).gray,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.insights});

  final WirdInsights insights;

  @override
  Widget build(BuildContext context) {
    final today = insights.today;
    final palette = AppPaletteOverride.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 20.h),
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _BigRing(
                  title: 'الاستماع',
                  fraction: today.listeningFraction,
                  center: formatArabicClockDuration(
                    Duration(seconds: today.listenedSeconds),
                  ),
                  caption: 'من ${toArabicDigits('${today.goals.listeningMinutes}')} دقيقة',
                  color: palette.primaryPurple,
                  met: today.listeningMet,
                ),
              ),
              Expanded(
                child: _BigRing(
                  title: 'القراءة',
                  fraction: today.readingFraction,
                  center: toArabicDigits('${today.pagesRead}'),
                  caption: 'من ${toArabicDigits('${today.goals.readingPages}')} صفحة',
                  color: palette.primaryPurple,
                  met: today.readingMet,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            WirdLabels.headline(today),
            textAlign: TextAlign.center,
            style: TextStyles.titleSmall.copyWith(
              color: palette.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (WirdLabels.remaining(today) case final remaining?) ...[
            SizedBox(height: 4.h),
            Text(
              remaining,
              textAlign: TextAlign.center,
              style: TextStyles.caption.copyWith(color: palette.gray),
            ),
          ],
        ],
      ),
    );
  }
}

class _BigRing extends StatelessWidget {
  const _BigRing({
    required this.title,
    required this.fraction,
    required this.center,
    required this.caption,
    required this.color,
    required this.met,
  });

  final String title;
  final double fraction;
  final String center;
  final String caption;
  final Color color;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      label: '$title: $center $caption',
      excludeSemantics: true,
      child: Column(
        children: [
          WirdRing(
            progress: fraction,
            size: 120.r,
            strokeWidth: 11.r,
            color: color,
            trackColor: palette.lightGray,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (met) ...[
                  Icon(Icons.check_circle_rounded, size: 20.r, color: color),
                  SizedBox(width: 4.w),
                ],
                Text(
                  center,
                  style: TextStyles.headlineSmall.copyWith(
                    color: palette.primaryText,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: TextStyles.titleSmall.copyWith(
              color: palette.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            caption,
            style: TextStyles.caption.copyWith(color: palette.gray),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.insights});

  final WirdInsights insights;

  @override
  Widget build(BuildContext context) {
    final weekMinutes = insights.weekListenedSeconds ~/ 60;
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.local_fire_department_rounded,
            iconColor: AppPaletteOverride.of(context).purpleText,
            label: 'السلسلة',
            value: toArabicDigits('${insights.currentStreak}'),
            unit: WirdLabels.dayUnit(insights.currentStreak),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _StatTile(
            icon: Icons.date_range_rounded,
            iconColor: AppPaletteOverride.of(context).purpleText,
            label: 'استماع هذا الأسبوع',
            value: toArabicDigits('$weekMinutes'),
            unit: 'دقيقة',
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _StatTile(
            icon: Icons.emoji_events_rounded,
            iconColor: AppPaletteOverride.of(context).purpleText,
            label: 'الأفضل',
            value: toArabicDigits('${insights.bestStreak}'),
            unit: WirdLabels.dayUnit(insights.bestStreak),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      label: '$label: $value $unit',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
        decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
        child: Column(
          children: [
            Icon(icon, size: 22.r, color: iconColor),
            SizedBox(height: 8.h),
            Text(
              value,
              style: TextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: palette.primaryText,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              unit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.caption.copyWith(color: palette.gray),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.caption.copyWith(
                color: palette.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalsAndReminder extends StatelessWidget {
  const _GoalsAndReminder({required this.insights});

  final WirdInsights insights;

  static final String _reminderSubtitle =
      'تذكير يومي الساعة ${toArabicDigits('${SyncQuranWirdReminderUseCase.reminderHour % 12}')} مساءً';

  @override
  Widget build(BuildContext context) {
    final goals = insights.goals;
    return BlocListener<QuranWirdReminderCubit, NotificationToggleState>(
      listenWhen:
          (previous, current) =>
              current.notice != null &&
              !identical(previous.notice, current.notice),
      listener: (context, state) {
        final notice = state.notice!;
        if (notice.isError) {
          showErrorSnackbar(context, notice.message);
        } else {
          showInfoSnackbar(context, notice.message);
        }
      },
      child: SettingsGroup(
        title: 'الأهداف والتذكير',
        children: [
          SettingsTile(
            icon: Icons.headphones_rounded,
            title: 'هدف الاستماع',
            subtitle: '${toArabicDigits('${goals.listeningMinutes}')} دقيقة يومياً',
            trailing: const _EditLabel(),
            onTap: () => _editGoals(context, insights),
          ),
          SettingsTile(
            icon: Icons.menu_book_rounded,
            title: 'هدف القراءة',
            subtitle: '${toArabicDigits('${goals.readingPages}')} صفحة يومياً',
            trailing: const _EditLabel(),
            onTap: () => _editGoals(context, insights),
          ),
          BlocBuilder<QuranWirdReminderCubit, NotificationToggleState>(
            builder: (context, state) {
              final onChanged =
                  state.isBusy ? null : context.read<QuranWirdReminderCubit>().toggle;
              return SettingsTile(
                icon: Icons.notifications_active_rounded,
                iconColor: AppPaletteOverride.of(context).purpleText,
                iconBackground: AppPaletteOverride.of(context).primarySoft,
                title: 'تذكير الورد',
                subtitle: _reminderSubtitle,
                onTap: onChanged == null ? null : () => onChanged(!state.enabled),
                trailing: AppSwitch(
                  value: state.enabled,
                  semanticLabel: 'تذكير الورد',
                  onChanged: onChanged,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EditLabel extends StatelessWidget {
  const _EditLabel();

  @override
  Widget build(BuildContext context) => Text(
    'تعديل',
    style: TextStyles.actionLabel.copyWith(
      color: AppPaletteOverride.of(context).purpleText,
    ),
  );
}
