import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/app_switch.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/loading_progress_indicator.dart';
import 'package:mishkat_almasabih/core/widgets/settings_group.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/logic/notifications/prayer_notifications_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/logic/prayer_times_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/ui/widgets/location_selection_dialog.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/ui/widgets/next_prayer_card.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/ui/widgets/prayer_times_grid.dart';

/// Today's countdown to the next prayer, the times of any day, and the
/// location and alert settings behind them.
class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PrayerTimesCubit>().init();
  }

  void _chooseLocation() {
    final cubit = context.read<PrayerTimesCubit>();
    showPrayerLocationSheet(
      context,
      current: cubit.currentLocation,
      onSelected: cubit.updateLocation,
      onUseCurrentLocation: cubit.useCurrentLocation,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PrayerNotificationsCubit>()..load(),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
          body: SafeArea(
            bottom: false,
            child: BlocConsumer<PrayerTimesCubit, PrayerTimesState>(
              listenWhen: (_, current) => current is PrayerTimesError,
              listener:
                  (context, state) => showErrorSnackbar(
                    context,
                    (state as PrayerTimesError).message,
                  ),
              // The cubit ticks every second; only the countdown follows
              // the ticks (see _Countdown). A failure that keeps the old
              // times is reported by the listener alone.
              buildWhen: (previous, current) {
                if (current is PrayerTimesError) {
                  return previous is! PrayerTimesLoaded;
                }
                if (previous is PrayerTimesLoaded &&
                    current is PrayerTimesLoaded) {
                  return previous.date != current.date ||
                      previous.selectedDate != current.selectedDate ||
                      !identical(
                        previous.selectedTimes,
                        current.selectedTimes,
                      ) ||
                      previous.nextPrayerTime != current.nextPrayerTime;
                }
                return true;
              },
              builder: (context, state) {
                final cubit = context.read<PrayerTimesCubit>();
                return Column(
                  children: [
                    const DetailHeader(
                      title: 'مواقيت الصلاة',
                      showDivider: false,
                    ),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: switch (state) {
                            PrayerTimesLoaded() => _Timetable(
                              state: state,
                              city: cubit.currentLocation.cityName,
                              onChangeLocation: _chooseLocation,
                            ),
                            PrayerTimesError(:final message) =>
                              StateMessage.error(
                                message: message,
                                onRetry: cubit.init,
                              ),
                            _ => loadingProgressIndicator(),
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Timetable extends StatelessWidget {
  const _Timetable({
    required this.state,
    required this.city,
    required this.onChangeLocation,
  });

  final PrayerTimesLoaded state;
  final String city;
  final VoidCallback onChangeLocation;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrayerTimesCubit>();

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s3.h,
        AppSpacing.gutter.w,
        AppSpacing.s6.h,
      ),
      children: [
        _LocationRow(city: city, onTap: onChangeLocation),
        SizedBox(height: AppSpacing.s2.h),
        const _Countdown(),
        SizedBox(height: AppSpacing.s6.h),
        _DayNavigator(
          date: state.selectedDate,
          isToday: state.isShowingToday,
          onPrevious: () => cubit.showAdjacentDay(-1),
          onNext: () => cubit.showAdjacentDay(1),
          onToday: cubit.showToday,
        ),
        SizedBox(height: AppSpacing.s3.h),
        BlocSelector<PrayerNotificationsCubit, PrayerNotificationsState, bool>(
          selector: (notifications) => notifications.enabled,
          builder:
              (context, notificationsEnabled) => PrayerTimesList(
                times: state.selectedTimes,
                isToday: state.isShowingToday,
                isPastDay: state.selectedDate.isBefore(state.date),
                notificationsEnabled: notificationsEnabled,
                nextPrayerTime: state.nextPrayerTime,
              ),
        ),
        SizedBox(height: AppSpacing.s6.h),
        const _Settings(),
      ],
    );
  }
}

/// The next-prayer card, the only part rebuilt on every tick.
class _Countdown extends StatelessWidget {
  const _Countdown();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      buildWhen: (_, current) => current is PrayerTimesLoaded,
      builder: (context, state) {
        if (state case PrayerTimesLoaded(
          nextPrayerLabel: final label?,
          nextPrayerTime: final time?,
          remaining: final remaining?,
        )) {
          return NextPrayerCard(
            nextPrayerLabel: label,
            nextPrayerTime: time,
            remaining: remaining,
            previousPrayerLabel: state.previousPrayerLabel,
            previousPrayerTime: state.previousPrayerTime,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

/// The city the times are calculated for, as a quiet row with "تغيير".
class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.city, required this.onTap});

  final String city;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md.r),
    );
    return Semantics(
      onTap: onTap,
      button: true,
      label: 'موقع المواقيت: $city، تغيير',
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: AppSizes.button.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.s2.w),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18.r,
                    color: palette.secondaryText,
                  ),
                  SizedBox(width: AppSpacing.s2.w),
                  Expanded(
                    child: Text(
                      city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.titleSmall.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.s2.w),
                  Text(
                    'تغيير',
                    style: TextStyles.actionLabel.copyWith(
                      color: palette.purpleText,
                    ),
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

class _DayNavigator extends StatelessWidget {
  const _DayNavigator({
    required this.date,
    required this.isToday,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final DateTime date;
  final bool isToday;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Row(
      children: [
        AppIconButton(
          tooltip: 'اليوم السابق',
          icon: Icons.arrow_back_rounded,
          variant: AppIconButtonVariant.outlined,
          onPressed: onPrevious,
        ),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            onTap: isToday ? null : onToday,
            child: Column(
              children: [
                Text(
                  '${arabicWeekday(date)}، ${formatArabicHijriDate(date)}',
                  textAlign: TextAlign.center,
                  style: TextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: palette.primaryText,
                  ),
                ),
                Text(
                  isToday
                      ? '${formatArabicGregorianDate(date)} · اليوم'
                      : '${formatArabicGregorianDate(date)} · العودة لليوم',
                  textAlign: TextAlign.center,
                  style: TextStyles.caption.copyWith(
                    color: isToday ? palette.gray : palette.purpleText,
                    fontWeight: isToday ? FontWeight.w500 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        AppIconButton(
          tooltip: 'اليوم التالي',
          icon: Icons.arrow_forward_rounded,
          variant: AppIconButtonVariant.outlined,
          onPressed: onNext,
        ),
      ],
    );
  }
}

/// Prayer alerts on/off and how the times are calculated.
class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PrayerNotificationsCubit, PrayerNotificationsState>(
      listenWhen:
          (previous, current) =>
              current.notice != null &&
              !identical(previous.notice, current.notice),
      listener: (context, state) {
        final notice = state.notice!;
        notice.isError
            ? showErrorSnackbar(context, notice.message)
            : showInfoSnackbar(context, notice.message);
      },
      builder: (context, state) {
        final cubit = context.read<PrayerNotificationsCubit>();
        return SettingsGroup(
          title: 'الإعدادات',
          children: [
            SettingsTile(
              icon: Icons.notifications_none_rounded,
              title: 'تنبيهات الصلاة',
              subtitle: state.enabled ? 'تصلك عند دخول كل وقت' : 'معطّلة',
              onTap: state.isBusy ? null : () => cubit.toggle(!state.enabled),
              trailing: AppSwitch(
                value: state.enabled,
                semanticLabel: 'تنبيهات الصلاة',
                onChanged: state.isBusy ? null : cubit.toggle,
              ),
            ),
            const SettingsTile(
              icon: Icons.calculate_outlined,
              title: 'طريقة الحساب',
              subtitle: 'الهيئة المصرية العامة للمساحة · المذهب الشافعي',
            ),
          ],
        );
      },
    );
  }
}
