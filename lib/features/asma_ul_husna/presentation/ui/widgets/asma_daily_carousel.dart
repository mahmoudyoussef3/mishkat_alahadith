import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_daily_names.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_daily/asma_daily_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/helpers/asma_labels.dart';
import 'package:shimmer/shimmer.dart';

/// Today's names in a horizontal row, so all 99 are recited in a week.
class AsmaDailyCarousel extends StatelessWidget {
  const AsmaDailyCarousel({super.key, required this.onOpen});

  final ValueChanged<AsmaName> onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AsmaDailyCubit, AsmaDailyState>(
      builder:
          (context, state) => UmmahSection(
            title: switch (state) {
              AsmaDailyLoaded(:final daily) =>
                'أسماء اليوم · ${asmaWeekdayName(daily.day)}',
              _ => 'أسماء اليوم',
            },
            child: switch (state) {
              AsmaDailyLoading() => const _CarouselShimmer(),
              AsmaDailyLoaded(:final daily) => _Carousel(
                daily: daily,
                onOpen: onOpen,
              ),
              AsmaDailyEmpty() => const _Note(
                icon: Icons.event_busy_outlined,
                text: 'لا توجد أسماء محددة لهذا اليوم',
              ),
              AsmaDailyFailure(:final message) => _Note(
                icon: Icons.cloud_off_outlined,
                text: message,
                onRetry: context.read<AsmaDailyCubit>().load,
              ),
            },
          ),
    );
  }
}

class _Carousel extends StatelessWidget {
  const _Carousel({required this.daily, required this.onOpen});

  final AsmaDailyNames daily;
  final ValueChanged<AsmaName> onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 128.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
            itemCount: daily.names.length,
            separatorBuilder: (_, _) => SizedBox(width: AppSpacing.s3.w),
            itemBuilder: (context, index) {
              final name = daily.names[index];
              return _DailyNameCard(name: name, onTap: () => onOpen(name));
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter.w,
            AppSpacing.s2.h,
            AppSpacing.gutter.w,
            0,
          ),
          child: Text(
            '${arabicCount(daily.names.length, asmaNameNoun)} تُذكر اليوم، '
            'لتتمّ الأسماء كلها في أسبوع',
            style: TextStyles.caption.copyWith(color: palette.gray),
          ),
        ),
      ],
    );
  }
}

class _DailyNameCard extends StatelessWidget {
  const _DailyNameCard({required this.name, required this.onTap});

  final AsmaName name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: true,
      label: '${name.arabic}، ${name.transliteration}',
      excludeSemantics: true,
      child: SizedBox(
        width: 128.w,
        child: Material(
          color: palette.primarySoft,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.s3.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: UmmahNumberBadge(number: name.number, size: 28.r),
                  ),
                  const Spacer(),
                  Text(
                    name.arabic,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.arabicTitle.copyWith(
                      fontSize: 22.sp,
                      color: palette.darkPurpleText,
                    ),
                  ),
                  Text(
                    name.transliteration,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.caption.copyWith(
                      color: palette.secondaryText,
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

/// The day's names could not be shown: nothing set for today, or a
/// failure with a retry.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final onRetry = this.onRetry;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
      child: UmmahCard(
        padding: EdgeInsets.zero,
        child:
            onRetry == null
                ? StateMessage(icon: icon, title: text)
                : StateMessage.error(message: text, onRetry: onRetry),
      ),
    );
  }
}

class _CarouselShimmer extends StatelessWidget {
  const _CarouselShimmer();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      label: 'جارٍ التحميل',
      child: Shimmer.fromColors(
        baseColor: palette.shimmerBase,
        highlightColor: palette.shimmerHighlight,
        child: SizedBox(
          height: 128.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
            itemCount: 4,
            separatorBuilder: (_, _) => SizedBox(width: AppSpacing.s3.w),
            itemBuilder:
                (_, _) => Container(
                  width: 128.w,
                  decoration: BoxDecoration(
                    color: palette.shimmerBase,
                    borderRadius: BorderRadius.circular(AppRadius.lg.r),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
