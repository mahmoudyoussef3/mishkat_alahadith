import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/models/mushaf_reader_args.dart';

import '../../../domain/entities/wird_insights.dart';
import '../../logic/wird_progress_cubit.dart';
import '../helpers/wird_labels.dart';
import 'wird_week_strip.dart';

/// Home's daily wird on the card surface: today's listening and reading
/// against the goals as accent bars, the streak, the week, and a way back
/// into each (reading is the primary action). Tapping the header opens the
/// insights.
///
/// [compact] draws only the figures — the streak and today's two goals —
/// in a short card that opens the insights, for screens where the wird is
/// a glance rather than the point.
class HomeWirdCard extends StatefulWidget {
  const HomeWirdCard({
    super.key,
    this.listeningRoute = Routes.quranHub,
    this.compact = false,
  });

  final String listeningRoute;
  final bool compact;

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
            duration: AppMotion.base,
            child: switch (state) {
              WirdProgressLoading() => _WirdCardPlaceholder(
                compact: widget.compact,
              ),
              WirdProgressFailed(:final message) => _WirdCardError(
                message: message,
              ),
              final WirdProgressLoaded loaded when widget.compact =>
                _CompactWirdBody(state: loaded),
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
    void listen() => context.pushNamed(listeningRoute);
    void read() => context.pushNamed(
      Routes.mushafReader,
      arguments: MushafReaderArgs(initialPage: state.lastReadPage ?? 1),
    );
    final listenAction = state.isListening ? 'يُتلى الآن' : 'استمع';
    final readAction = state.lastReadPage == null ? 'ابدأ القراءة' : 'تابع';

    return _WirdCardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(insights: insights),
          SizedBox(height: 12.h),
          _TrackRow(
            title: 'الاستماع',
            unit: 'دقيقة',
            icon: Icons.headphones_rounded,
            fraction: today.listeningFraction,
            value: WirdLabels.ratio(
              today.listenedMinutes,
              today.goals.listeningMinutes,
            ),
            met: today.listeningMet,
            action: listenAction,
            onTap: listen,
          ),
          SizedBox(height: 12.h),
          _TrackRow(
            title: 'القراءة',
            unit: 'صفحة',
            icon: Icons.menu_book_rounded,
            fraction: today.readingFraction,
            value: WirdLabels.ratio(today.pagesRead, today.goals.readingPages),
            met: today.readingMet,
            action: readAction,
            onTap: read,
          ),
          SizedBox(height: 12.h),
          // The rows above carry these actions for screen readers.
          ExcludeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: listen,
                    icon: Icon(
                      state.isListening
                          ? Icons.graphic_eq_rounded
                          : Icons.headphones_rounded,
                    ),
                    label: Text(listenAction),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: FilledButton(onPressed: read, child: Text(readAction)),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          WirdWeekStrip(week: insights.week),
        ],
      ),
    );
  }
}

/// The wird at a glance: the streak and today's two goals as rings, the
/// whole card opening the insights.
class _CompactWirdBody extends StatelessWidget {
  const _CompactWirdBody({required this.state});

  final WirdProgressLoaded state;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final insights = state.insights;
    final today = insights.today;
    final listening = WirdLabels.ratio(
      today.listenedMinutes,
      today.goals.listeningMinutes,
    );
    final reading = WirdLabels.ratio(today.pagesRead, today.goals.readingPages);
    return Semantics(
      button: true,
      label:
          'وردك اليوم: الاستماع $listening دقيقة، القراءة $reading صفحة، '
          '${WirdLabels.streak(insights.currentStreak)}. عرض التفاصيل',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          onTap: () => context.pushNamed(Routes.quranWird),
          child: Ink(
            padding: EdgeInsets.all(AppSpacing.s3.r),
            decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.insights_rounded,
                      size: 20.r,
                      color: palette.primaryGold,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'وردك اليوم',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.titleMedium.copyWith(
                          color: palette.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _StreakBadge(days: insights.currentStreak),
                    Icon(Icons.chevron_right_rounded, color: palette.gray),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: _GoalRing(
                        icon: Icons.headphones_rounded,
                        label: 'الاستماع',
                        value: listening,
                        unit: 'دقيقة',
                        fraction: today.listeningFraction,
                        met: today.listeningMet,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _GoalRing(
                        icon: Icons.menu_book_rounded,
                        label: 'القراءة',
                        value: reading,
                        unit: 'صفحة',
                        fraction: today.readingFraction,
                        met: today.readingMet,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One goal at a glance: a small ring around its icon, its name, and how
/// far today has come, on a sunken tile.
class _GoalRing extends StatelessWidget {
  const _GoalRing({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.fraction,
    required this.met,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final double fraction;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ring = 36.r;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: AppSurfaces.sunken(palette, radius: AppRadius.md.r),
      child: Row(
        children: [
          SizedBox.square(
            dimension: ring,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: fraction.clamp(0.0, 1.0)),
                  duration: AppMotion.base,
                  curve: AppMotion.curve,
                  builder:
                      (context, value, _) => CircularProgressIndicator(
                        value: value,
                        strokeWidth: 3.5,
                        strokeCap: StrokeCap.round,
                        color: palette.primaryGold,
                        backgroundColor: palette.mediumGray,
                      ),
                ),
                Icon(
                  met ? Icons.check_rounded : icon,
                  size: 16.r,
                  color: palette.goldInk,
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption.copyWith(color: palette.gray),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      TextSpan(
                        text: ' $unit',
                        style: TextStyles.caption.copyWith(color: palette.gray),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.titleSmall.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The card surface the wird is drawn on, in every state.
class _WirdCardSurface extends StatelessWidget {
  const _WirdCardSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsets.all(AppSpacing.s4.r),
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: child,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.insights});

  final WirdInsights insights;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final remaining = WirdLabels.remaining(insights.today);

    return Semantics(
      button: true,
      label: 'الورد اليومي، عرض التفاصيل',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        onTap: () => context.pushNamed(Routes.quranWird),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'وردك اليوم',
                    style: TextStyles.titleLarge.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                  Text(
                    remaining ?? WirdLabels.headline(insights.today),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption.copyWith(color: palette.gray),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            _StreakBadge(days: insights.currentStreak),
            SizedBox(width: 4.w),
            Icon(Icons.chevron_right_rounded, color: palette.gray),
          ],
        ),
      ),
    );
  }
}

/// The streak as a badge: gold once a day is kept, neutral before.
class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final active = days > 0;
    return AppBadge(
      icon: Icons.local_fire_department_rounded,
      label: WirdLabels.streak(days),
      background: active ? palette.goldSoft : palette.lightGray,
      foreground: active ? palette.goldInk : palette.secondaryText,
    );
  }
}

/// One goal: its name, how far today has come, and a gold bar on the
/// sunken track. Tapping it does what its action says.
class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.title,
    required this.unit,
    required this.icon,
    required this.fraction,
    required this.value,
    required this.met,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String unit;
  final IconData icon;
  final double fraction;
  final String value;
  final bool met;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: true,
      label: '$title: $value $unit، $action',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    met ? Icons.check_circle_rounded : icon,
                    size: 20.r,
                    color: palette.primaryGold,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.titleSmall.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    value,
                    style: TextStyles.titleSmall.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    unit,
                    style: TextStyles.caption.copyWith(color: palette.gray),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              _WirdBar(fraction: fraction),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's progress toward a goal: gold on the sunken track, easing to its
/// value.
class _WirdBar extends StatelessWidget {
  const _WirdBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: fraction.clamp(0.0, 1.0)),
        duration: AppMotion.base,
        curve: AppMotion.curve,
        builder:
            (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6.h,
              color: palette.primaryGold,
              backgroundColor: palette.lightGray,
            ),
      ),
    );
  }
}

/// Holds the card's place while the progress loads, so Home does not jump.
class _WirdCardPlaceholder extends StatelessWidget {
  const _WirdCardPlaceholder({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    Widget block(double height, {double? width}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: palette.shimmerBase,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
      ),
    );
    if (compact) {
      return Semantics(
        label: 'جارٍ التحميل',
        child: _WirdCardSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              block(20.h, width: 120.w),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(child: block(52.h)),
                  SizedBox(width: 8.w),
                  Expanded(child: block(52.h)),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return Semantics(
      label: 'جارٍ التحميل',
      child: _WirdCardSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            block(20.h, width: 120.w),
            SizedBox(height: 8.h),
            block(12.h, width: 180.w),
            SizedBox(height: 20.h),
            block(6.h),
            SizedBox(height: 24.h),
            block(6.h),
            SizedBox(height: 20.h),
            block(AppSizes.button.h),
            SizedBox(height: 16.h),
            block(44.h),
          ],
        ),
      ),
    );
  }
}

class _WirdCardError extends StatelessWidget {
  const _WirdCardError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return _WirdCardSurface(
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: palette.error),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              message,
              style: TextStyles.bodyMedium.copyWith(
                color: palette.secondaryText,
              ),
            ),
          ),
          TextButton(
            onPressed: context.read<WirdProgressCubit>().load,
            child: const Text('أعد المحاولة'),
          ),
        ],
      ),
    );
  }
}
