import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/helpers/functions.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_text.dart';
import 'package:mishkat_almasabih/core/notification/hadith_refresh_notifier.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/mishkat_arch.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/hadith_daily/presentation/logic/daily_hadith_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/ui/widgets/bookmark_appbar_action.dart';
import 'package:shimmer/shimmer.dart';

/// The daily hadith with its source, grade, and a link to its explanation.
class HadithOfTheDayCard extends StatefulWidget {
  const HadithOfTheDayCard({super.key});

  @override
  State<HadithOfTheDayCard> createState() => _HadithOfTheDayCardState();
}

class _HadithOfTheDayCardState extends State<HadithOfTheDayCard> {
  final HadithRefreshNotifier _notifier = HadithRefreshNotifier();

  @override
  void initState() {
    super.initState();
    _notifier.addListener(_reload);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    _notifier.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    context.read<DailyHadithCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DailyHadithCubit, DailyHadithState>(
      builder:
          (context, state) => switch (state) {
            // Rebuilt with each new hadith, so the day it names never lags
            // behind the hadith below it.
            DailyHadithSuccess(:final dailyHadithModel) => _FeaturedHadith(
              hadith: dailyHadithModel,
              today: DateTime.now(),
            ),
            DailyHadithFailure() => _Titled(
              child: _LoadError(onRetry: _reload),
            ),
            _ => const _Titled(child: _FeaturedShimmer()),
          },
    );
  }
}

class _FeaturedHadith extends StatelessWidget {
  const _FeaturedHadith({required this.hadith, required this.today});

  final ExplainedHadith hadith;
  final DateTime today;

  void _openExplanation(BuildContext context) =>
      context.pushNamed(Routes.hadithOfTheDay, arguments: hadith);

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final rawText = hadith.hadeeth?.trim() ?? '';
    final text = HadithTextParts.typeset(rawText);
    final source = toArabicDigits(hadith.attribution?.trim() ?? '');
    final grade = HadithGrade.tryParse(hadith.grade);
    final radius = BorderRadius.circular(AppRadius.lg.r);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: palette.isDark ? AppShadows.raised(palette) : null,
      ),
      child: Material(
        color: palette.isDark ? palette.heroBackground : palette.cardBackground,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.border),
        ),
        child: Stack(
          children: [
            // The niche stands at the end edge, behind the text.
            PositionedDirectional(
              top: 12.h,
              end: 16.w,
              child: MishkatArch(
                color:
                    palette.isDark
                        ? palette.goldBright.withValues(alpha: 0.4)
                        : palette.ornament.withValues(alpha: 0.52),
                width: 96.r,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Only the hadith opens its explanation, so a tap that just
                // misses a footer action does nothing.
                InkWell(
                  onTap: () => _openExplanation(context),
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      20.w,
                      18.h,
                      20.w,
                      16.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Label(today: today),
                        SizedBox(height: 12.h),
                        Text(
                          text.isEmpty ? 'نص الحديث غير متوفر' : text,
                          textAlign: TextAlign.start,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.readingLarge.copyWith(
                            fontSize: 22.sp,
                            color:
                                palette.isDark
                                    ? palette.onHeader
                                    : palette.primaryText,
                          ),
                        ),
                        if (source.isNotEmpty || grade != null) ...[
                          SizedBox(height: 12.h),
                          _SourceLine(source: source, grade: grade),
                        ],
                      ],
                    ),
                  ),
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  color:
                      palette.isDark
                          ? palette.onHeaderMuted.withValues(alpha: 0.2)
                          : palette.border,
                ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(8.w, 8.h, 16.w, 8.h),
                  child: _FooterActions(
                    hadithId: hadith.id,
                    rawText: rawText,
                    text: text,
                    source: source,
                    onExplain: () => _openExplanation(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "حديث اليوم · ٣ ديسمبر".
class _Label extends StatelessWidget {
  const _Label({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final style = TextStyles.caption.copyWith(
      fontSize: 13.sp,
      fontWeight: FontWeight.w600,
      color: palette.isDark ? palette.onHeaderMuted : palette.goldInk,
    );

    return Wrap(
      spacing: 8.w,
      runSpacing: 2.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(header: true, child: Text('حديث اليوم', style: style)),
        Text(
          formatArabicGregorianDate(today),
          style: style.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

/// Save, share and copy on one side; "الشرح" on the other.
class _FooterActions extends StatelessWidget {
  const _FooterActions({
    required this.hadithId,
    required this.rawText,
    required this.text,
    required this.source,
    required this.onExplain,
  });

  final String? hadithId;

  /// The text as the API sent it, saved as is so a bookmark made here
  /// matches one made from the hadith's own screen.
  final String rawText;

  /// The text with typographic quotes, for sharing and copying.
  final String text;
  final String source;
  final VoidCallback onExplain;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final iconVariant =
        palette.isDark
            ? AppIconButtonVariant.onHeader
            : AppIconButtonVariant.ghost;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BookmarkAppBarAction(
              bookName: '',
              bookSlug: '',
              chapter: '',
              hadithNumber: '',
              bookmarkId: hadithId,
              hadithText: rawText,
              variant: iconVariant,
              icon: Icons.bookmark_border_rounded,
            ),
            AppIconButton(
              tooltip: 'مشاركة الحديث',
              icon: Icons.share_outlined,
              variant: iconVariant,
              onPressed:
                  text.isEmpty
                      ? null
                      : () => shareHadithAsImage(
                        context,
                        text: text,
                        source: source.isEmpty ? null : source,
                      ),
            ),
            AppIconButton(
              tooltip: 'نسخ الحديث',
              icon: Icons.content_copy_outlined,
              variant: iconVariant,
              onPressed:
                  text.isEmpty ? null : () => copyHadithText(context, text),
            ),
          ],
        ),
        _ExplainButton(onPressed: onExplain),
      ],
    );
  }
}

/// The source on one side, the grade on the other. The source wraps rather
/// than truncating: trust is never the part that gets cut.
class _SourceLine extends StatelessWidget {
  const _SourceLine({required this.source, required this.grade});

  final String source;
  final HadithGrade? grade;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final grade = this.grade;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child:
              source.isEmpty
                  ? const SizedBox.shrink()
                  : Text(
                    source,
                    style: TextStyles.caption.copyWith(
                      fontSize: 13.sp,
                      color:
                          palette.isDark
                              ? palette.onHeaderMuted
                              : palette.secondaryText,
                    ),
                  ),
        ),
        if (grade != null) ...[SizedBox(width: 8.w), GradeBadge(grade: grade)],
      ],
    );
  }
}

/// Opens the explanation for the daily hadith.
class _ExplainButton extends StatelessWidget {
  const _ExplainButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final radius = BorderRadius.circular(AppRadius.md.r);
    final foreground =
        palette.isDark ? palette.heroBackground : palette.purpleText;

    return Semantics(
      button: true,
      child: Material(
        color: palette.isDark ? palette.onHeader : palette.primarySoft,
        borderRadius: radius,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: SizedBox(
            height: AppSizes.touchTarget.r,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 10.w, 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'الشرح',
                    style: TextStyles.actionLabel.copyWith(color: foreground),
                  ),
                  SizedBox(width: 2.w),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20.r,
                    color: foreground,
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

/// Keeps the section named while the card itself can't show its label:
/// during loading and after a failure.
class _Titled extends StatelessWidget {
  const _Titled({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('حديث اليوم', style: TextStyles.sectionTitle),
        ),
        SizedBox(height: 12.h),
        child,
      ],
    );
  }
}

class _FeaturedShimmer extends StatelessWidget {
  const _FeaturedShimmer();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);

    return Shimmer.fromColors(
      baseColor: palette.shimmerBase,
      highlightColor: palette.shimmerHighlight,
      child: Container(
        height: 260.h,
        decoration: BoxDecoration(
          color: palette.shimmerBase,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);

    return DecoratedBox(
      decoration: AppSurfaces.card(palette, shadow: false),
      child: StateMessage(
        icon: Icons.cloud_off_rounded,
        title: 'تعذر تحميل حديث اليوم',
        subtitle: 'تحقق من اتصالك بالإنترنت ثم حاول مرة أخرى',
        actionLabel: 'إعادة المحاولة',
        actionIcon: Icons.refresh_rounded,
        onAction: onRetry,
        tone: StateTone.error,
      ),
    );
  }
}
