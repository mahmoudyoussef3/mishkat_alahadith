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
/// against the goals as two accent rings side by side, the streak, the
/// week, and a way back into each (reading is the primary action). Tapping
/// the header opens the insights.
///
/// [compact] draws only the figures — the streak and today's two goals —
/// in a short card that opens the insights, for screens where the wird is
/// a glance rather than the point.
class HomeWirdCard extends StatefulWidget {
  const HomeWirdCard({
    super.key,
    this.listeningRoute = Routes.quranHub,
    this.compact = false,
    this.embedded = false,
  });

  final String listeningRoute;
  final bool compact;

  /// Draws the daily progress and actions inside another card.
  final bool embedded;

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
                embedded: widget.embedded,
              ),
              WirdProgressFailed(:final message) => _WirdCardError(
                message: message,
                embedded: widget.embedded,
              ),
              final WirdProgressLoaded loaded when widget.compact =>
                _CompactWirdBody(state: loaded),
              final WirdProgressLoaded loaded => _WirdCardBody(
                state: loaded,
                listeningRoute: widget.listeningRoute,
                embedded: widget.embedded,
              ),
            },
          ),
    );
  }
}

class _WirdCardBody extends StatelessWidget {
  const _WirdCardBody({
    required this.state,
    required this.listeningRoute,
    required this.embedded,
  });

  final String listeningRoute;

  final WirdProgressLoaded state;
  final bool embedded;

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

    if (embedded) {
      return _WirdCardSurface(
        embedded: true,
        child: _EmbeddedWird(
          insights: insights,
          listening: _listeningGoal(today),
          reading: _readingGoal(today),
          listenAction: listenAction,
          readAction: readAction,
          onListen: listen,
          onRead: read,
        ),
      );
    }

    return _WirdCardSurface(
      embedded: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(insights: insights),
          SizedBox(height: 12.h),
          // Each ring sits above its button.
          Row(
            children: [
              Expanded(
                child: _GoalButton(
                  goal: _listeningGoal(today),
                  action: listenAction,
                  onTap: listen,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _GoalButton(
                  goal: _readingGoal(today),
                  action: readAction,
                  onTap: read,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // The rings above carry these actions for screen readers.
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

/// A small daily overview inside the Home Quran panel.
class _EmbeddedWird extends StatelessWidget {
  const _EmbeddedWird({
    required this.insights,
    required this.listening,
    required this.reading,
    required this.listenAction,
    required this.readAction,
    required this.onListen,
    required this.onRead,
  });

  final WirdInsights insights;
  final _Goal listening;
  final _Goal reading;
  final String listenAction;
  final String readAction;
  final VoidCallback onListen;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
            onTap: () => context.pushNamed(Routes.quranWird),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: AppSizes.touchTarget.r),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('وردك اليوم', style: TextStyles.titleMedium),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      WirdLabels.streak(insights.currentStreak),
                      textAlign: TextAlign.end,
                      style: TextStyles.caption.copyWith(color: palette.gray),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16.r,
                    color: palette.gray,
                  ),
                ],
              ),
            ),
          ),
          _EmbeddedGoal(goal: reading, action: readAction, onTap: onRead),
          SizedBox(height: 6.h),
          _EmbeddedGoal(goal: listening, action: listenAction, onTap: onListen),
        ],
      ),
    );
  }
}

class _EmbeddedGoal extends StatelessWidget {
  const _EmbeddedGoal({
    required this.goal,
    required this.action,
    required this.onTap,
  });

  final _Goal goal;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final progress = '${goal.value} ${goal.unit}';
    return Semantics(
      button: true,
      label: '${goal.label}: $progress، $action',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Row(
            children: [
              Icon(
                goal.met ? Icons.check_rounded : goal.icon,
                size: 18.r,
                color: palette.secondaryText,
              ),
              SizedBox(width: 10.w),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.label, style: TextStyles.titleSmall),
                    SizedBox(height: 2.h),
                    Text(
                      progress,
                      style: TextStyles.caption.copyWith(color: palette.gray),
                    ),
                    SizedBox(height: 5.h),
                    LinearProgressIndicator(
                      value: goal.fraction,
                      minHeight: 3.r,
                      borderRadius: BorderRadius.circular(3.r),
                      color: palette.purpleText,
                      backgroundColor: palette.lightGray,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  action,
                  textAlign: TextAlign.end,
                  style: TextStyles.actionLabel.copyWith(
                    color: palette.purpleText,
                  ),
                ),
              ),
            ],
          ),
        ),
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
    final listening = _listeningGoal(insights.today);
    final reading = _readingGoal(insights.today);
    return Semantics(
      button: true,
      label:
          'وردك اليوم: الاستماع ${listening.value} دقيقة، '
          'القراءة ${reading.value} صفحة، '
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
                      color: palette.purpleText,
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
                    Expanded(child: _GoalRing(goal: listening)),
                    SizedBox(width: 8.w),
                    Expanded(child: _GoalRing(goal: reading)),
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

/// One of today's two goals, as the card draws it.
typedef _Goal =
    ({
      IconData icon,
      String label,
      String value,
      String unit,
      double fraction,
      bool met,
    });

_Goal _listeningGoal(WirdDayProgress today) => (
  icon: Icons.headphones_rounded,
  label: 'الاستماع',
  value: WirdLabels.ratio(today.listenedMinutes, today.goals.listeningMinutes),
  unit: 'دقيقة',
  fraction: today.listeningFraction,
  met: today.listeningMet,
);

_Goal _readingGoal(WirdDayProgress today) => (
  icon: Icons.menu_book_rounded,
  label: 'القراءة',
  value: WirdLabels.ratio(today.pagesRead, today.goals.readingPages),
  unit: 'صفحة',
  fraction: today.readingFraction,
  met: today.readingMet,
);

/// One goal at a glance, on a sunken tile.
class _GoalRing extends StatelessWidget {
  const _GoalRing({required this.goal});

  final _Goal goal;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: AppSurfaces.sunken(palette, radius: AppRadius.md.r),
      child: _GoalFigure(
        goal: goal,
        ringSize: 36.r,
        strokeWidth: 3.5,
        iconSize: 16.r,
        trackColor: palette.mediumGray,
      ),
    );
  }
}

/// One goal on the full card, straight on its surface. Tapping it does
/// what its action says, and screen readers hear the goal, its value and
/// the action together.
class _GoalButton extends StatelessWidget {
  const _GoalButton({
    required this.goal,
    required this.action,
    required this.onTap,
  });

  final _Goal goal;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: true,
      label: '${goal.label}: ${goal.value} ${goal.unit}، $action',
      excludeSemantics: true,
      // Its own ink layer, so the ripple shows above the card's fill.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(4.r),
            child: _GoalFigure(
              goal: goal,
              ringSize: 44.r,
              strokeWidth: 4.5,
              iconSize: 20.r,
              trackColor: palette.lightGray,
            ),
          ),
        ),
      ),
    );
  }
}

/// A goal's ring around its icon (a check once met), easing to how far
/// today has come, with its name and "done / goal" value beside it.
class _GoalFigure extends StatelessWidget {
  const _GoalFigure({
    required this.goal,
    required this.ringSize,
    required this.strokeWidth,
    required this.iconSize,
    required this.trackColor,
  });

  final _Goal goal;
  final double ringSize;
  final double strokeWidth;
  final double iconSize;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Row(
      children: [
        SizedBox.square(
          dimension: ringSize,
          child: Stack(
            fit: StackFit.expand,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: goal.fraction.clamp(0.0, 1.0)),
                duration: AppMotion.base,
                curve: AppMotion.curve,
                builder:
                    (context, value, _) => CircularProgressIndicator(
                      value: value,
                      strokeWidth: strokeWidth,
                      strokeCap: StrokeCap.round,
                      color: palette.primaryPurple,
                      backgroundColor: trackColor,
                    ),
              ),
              Icon(
                goal.met ? Icons.check_rounded : goal.icon,
                size: iconSize,
                color: palette.purpleText,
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
                goal.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.caption.copyWith(color: palette.gray),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: goal.value,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    TextSpan(
                      text: ' ${goal.unit}',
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
    );
  }
}

/// The card surface the wird is drawn on, in every state.
class _WirdCardSurface extends StatelessWidget {
  const _WirdCardSurface({required this.child, required this.embedded});

  final Widget child;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    if (embedded) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        child: child,
      );
    }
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

/// Highlights an active streak.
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
      background: active ? palette.primaryPurple : palette.lightGray,
      foreground: active ? palette.offWhite : palette.secondaryText,
    );
  }
}

/// Holds the card's place while the progress loads, so Home does not jump.
class _WirdCardPlaceholder extends StatelessWidget {
  const _WirdCardPlaceholder({required this.compact, required this.embedded});

  final bool embedded;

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
    if (embedded) {
      return Semantics(
        label: 'جارٍ التحميل',
        child: _WirdCardSurface(
          embedded: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              block(18.h, width: 100.w),
              SizedBox(height: 14.h),
              block(46.h),
              SizedBox(height: 6.h),
              block(46.h),
            ],
          ),
        ),
      );
    }
    if (compact) {
      return Semantics(
        label: 'جارٍ التحميل',
        child: _WirdCardSurface(
          embedded: embedded,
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
        embedded: embedded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            block(20.h, width: 120.w),
            SizedBox(height: 8.h),
            block(12.h, width: 180.w),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(child: block(52.h)),
                SizedBox(width: 8.w),
                Expanded(child: block(52.h)),
              ],
            ),
            SizedBox(height: 16.h),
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
  const _WirdCardError({required this.message, required this.embedded});

  final bool embedded;

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return _WirdCardSurface(
      embedded: embedded,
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
