import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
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
                icon: Icons.event_busy_rounded,
                text: 'لا توجد أسماء محددة لهذا اليوم',
              ),
              AsmaDailyFailure(:final message) => _Note(
                icon: Icons.cloud_off_rounded,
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
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: daily.names.length,
            separatorBuilder: (_, _) => SizedBox(width: 10.w),
            itemBuilder: (context, index) {
              final name = daily.names[index];
              return _DailyNameCard(name: name, onTap: () => onOpen(name));
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
          child: Text(
            '${arabicCount(daily.names.length, asmaNameNoun)} تُذكر اليوم، '
            'لتتمّ الأسماء كلها في أسبوع',
            style: TextStyles.caption.copyWith(color: palette.secondaryText),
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
          borderRadius: BorderRadius.circular(20.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20.r),
            child: Padding(
              padding: EdgeInsets.all(12.r),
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
                      color: palette.purpleText,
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

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final onRetry = this.onRetry;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: UmmahCard(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        child: Row(
          children: [
            Icon(icon, size: 20.r, color: palette.gray),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                text,
                style: TextStyles.caption.copyWith(
                  fontSize: 13.sp,
                  color: palette.secondaryText,
                ),
              ),
            ),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
          ],
        ),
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
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: 4,
            separatorBuilder: (_, _) => SizedBox(width: 10.w),
            itemBuilder:
                (_, _) => Container(
                  width: 128.w,
                  decoration: BoxDecoration(
                    color: palette.cardBackground,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
