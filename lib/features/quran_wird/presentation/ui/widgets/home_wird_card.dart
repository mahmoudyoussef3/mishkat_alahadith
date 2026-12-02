import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/models/quran_hub_args.dart';

import '../../../domain/entities/wird_insights.dart';
import '../../logic/wird_progress_cubit.dart';
import '../helpers/wird_labels.dart';
import 'wird_ring.dart';
import 'wird_week_strip.dart';

/// Home's daily wird: today's listening and reading against the goals, the
/// streak, the week, and a way back into each. Tapping the header opens the
/// insights.
class HomeWirdCard extends StatefulWidget {
  const HomeWirdCard({super.key, this.listeningRoute = Routes.quranHub});

  final String listeningRoute;

  @override
  State<HomeWirdCard> createState() => _HomeWirdCardState();
}

class _HomeWirdCardState extends State<HomeWirdCard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// A day may have passed while the app was away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<WirdProgressCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WirdProgressCubit, WirdProgressState>(
      builder:
          (context, state) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: switch (state) {
              WirdProgressLoading() => const _WirdCardPlaceholder(),
              WirdProgressFailed(:final message) => _WirdCardError(
                message: message,
              ),
              final WirdProgressLoaded loaded => _WirdCardBody(
                state: loaded,
                listeningRoute: widget.listeningRoute,
              ),
            },
          ),
    );
  }
}

class _WirdCardBody extends StatelessWidget {
  const _WirdCardBody({required this.state, required this.listeningRoute});

  final String listeningRoute;

  final WirdProgressLoaded state;

  @override
  Widget build(BuildContext context) {
    final insights = state.insights;
    final today = insights.today;

    return HeroSurface(
      showImage: false,
      radius: 24.r,
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(insights: insights),
          SizedBox(height: 14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TrackTile(
                  title: 'الاستماع',
                  unit: 'دقيقة',
                  icon: Icons.headphones_rounded,
                  color: ColorsManager.lightPurple,
                  fraction: today.listeningFraction,
                  value: WirdLabels.ratio(
                    today.listenedMinutes,
                    today.goals.listeningMinutes,
                  ),
                  met: today.listeningMet,
                  live: state.isListening,
                  action: state.isListening ? 'يُتلى الآن' : 'استمع',
                  onTap: () => context.pushNamed(listeningRoute),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _TrackTile(
                  title: 'القراءة',
                  unit: 'صفحة',
                  icon: Icons.menu_book_rounded,
                  color: ColorsManager.goldBright,
                  fraction: today.readingFraction,
                  value: WirdLabels.ratio(
                    today.pagesRead,
                    today.goals.readingPages,
                  ),
                  met: today.readingMet,
                  action: state.lastReadPage == null ? 'ابدأ القراءة' : 'تابع',
                  onTap:
                      () => context.pushNamed(
                        Routes.quranHubPage,
                        arguments: MushafPageArgs(state.lastReadPage ?? 1),
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          WirdWeekStrip(week: insights.week),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.insights});

  final WirdInsights insights;

  @override
  Widget build(BuildContext context) {
    final white = ColorsManager.white;
    final remaining = WirdLabels.remaining(insights.today);

    return Semantics(
      button: true,
      label: 'الورد اليومي، عرض التفاصيل',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () => context.pushNamed(Routes.quranWird),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'وردك اليوم',
                    style: TextStyles.titleMedium.copyWith(
                      color: white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    remaining ?? WirdLabels.headline(insights.today),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption.copyWith(
                      color: white.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            _StreakChip(days: insights.currentStreak),
            SizedBox(width: 4.w),
            Icon(
              Icons.chevron_right_rounded,
              color: white.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final active = days > 0;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: ColorsManager.white.withValues(alpha: active ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 16.r,
            color:
                active
                    ? ColorsManager.goldBright
                    : ColorsManager.white.withValues(alpha: 0.5),
          ),
          SizedBox(width: 4.w),
          Text(
            WirdLabels.streak(days),
            style: TextStyles.chipLabel.copyWith(
              color: ColorsManager.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackTile extends StatelessWidget {
  const _TrackTile({
    required this.title,
    required this.unit,
    required this.icon,
    required this.color,
    required this.fraction,
    required this.value,
    required this.met,
    required this.action,
    required this.onTap,
    this.live = false,
  });

  final String title;
  final String unit;
  final IconData icon;
  final Color color;
  final double fraction;
  final String value;
  final bool met;
  final bool live;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final white = ColorsManager.white;
    return Semantics(
      button: true,
      label: '$title: $value $unit، $action',
      excludeSemantics: true,
      child: Material(
        color: white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
            child: Column(
              children: [
                WirdRing(
                  progress: fraction,
                  size: 76.r,
                  strokeWidth: 7.r,
                  color: color,
                  trackColor: white.withValues(alpha: 0.12),
                  child:
                      met
                          ? Icon(Icons.check_rounded, size: 30.r, color: color)
                          : Icon(icon, size: 24.r, color: color),
                ),
                SizedBox(height: 8.h),
                Text(
                  title,
                  style: TextStyles.chipLabel.copyWith(
                    color: white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: TextStyles.titleMedium.copyWith(
                    color: white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  unit,
                  style: TextStyles.caption.copyWith(
                    color: white.withValues(alpha: 0.6),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: live ? 0.32 : 0.18),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (live) ...[
                        Icon(
                          Icons.graphic_eq_rounded,
                          size: 14.r,
                          color: color,
                        ),
                        SizedBox(width: 4.w),
                      ],
                      Flexible(
                        child: Text(
                          action,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.chipLabel.copyWith(
                            color: color,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Holds the card's place while the progress loads, so Home does not jump.
class _WirdCardPlaceholder extends StatelessWidget {
  const _WirdCardPlaceholder();

  @override
  Widget build(BuildContext context) => HeroSurface(
    showImage: false,
    radius: 24.r,
    child: SizedBox(
      height: 250.h,
      child: Center(
        child: SizedBox.square(
          dimension: 22.r,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: ColorsManager.white.withValues(alpha: 0.7),
          ),
        ),
      ),
    ),
  );
}

class _WirdCardError extends StatelessWidget {
  const _WirdCardError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => HeroSurface(
    showImage: false,
    radius: 24.r,
    padding: EdgeInsets.all(16.r),
    child: Row(
      children: [
        Icon(Icons.error_outline_rounded, color: ColorsManager.goldBright),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            message,
            style: TextStyles.caption.copyWith(color: ColorsManager.white),
          ),
        ),
        TextButton(
          onPressed: context.read<WirdProgressCubit>().load,
          child: Text(
            'أعد المحاولة',
            style: TextStyles.chipLabel.copyWith(
              color: ColorsManager.goldBright,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}
