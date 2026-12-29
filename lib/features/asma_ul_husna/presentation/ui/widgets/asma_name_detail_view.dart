import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name_detail.dart';

/// One name in full: very large on the header surface between steps to the
/// names around it, with its meaning under it.
class AsmaNameDetailView extends StatelessWidget {
  const AsmaNameDetailView({
    super.key,
    required this.detail,
    required this.onPrevious,
    required this.onNext,
  });

  final AsmaNameDetail detail;

  /// Null while stepping is off, such as while the next name loads.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final name = detail.name;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s4.h,
        AppSpacing.gutter.w,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroSurface(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s3.w,
              AppSpacing.s3.h,
              AppSpacing.s3.w,
              AppSpacing.s6.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppIconButton(
                      tooltip: 'الاسم السابق',
                      icon: Icons.arrow_back_rounded,
                      variant: AppIconButtonVariant.glass,
                      onPressed: detail.hasPrevious ? onPrevious : null,
                    ),
                    const Spacer(),
                    _NumberBadge(number: name.number),
                    const Spacer(),
                    AppIconButton(
                      tooltip: 'الاسم التالي',
                      icon: Icons.arrow_forward_rounded,
                      variant: AppIconButtonVariant.glass,
                      onPressed: detail.hasNext ? onNext : null,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.s4.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name.arabic,
                    textAlign: TextAlign.center,
                    style: TextStyles.arabicTitle.copyWith(
                      fontSize: 60.sp,
                      height: 1.5,
                      color: palette.onHeader,
                    ),
                  ),
                ),
                if (name.transliteration.isNotEmpty)
                  Text(
                    name.transliteration,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: TextStyles.titleLarge.copyWith(
                      color: palette.onHeader,
                    ),
                  ),
                if (name.english.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.s1.h),
                  Text(
                    name.english,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: TextStyles.bodyLarge.copyWith(
                      color: palette.onHeaderMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: AppSpacing.s3.h),
          Text(
            'الاسم ${toArabicDigits('${name.number}')} من '
            '${toArabicDigits('${detail.total}')}',
            textAlign: TextAlign.center,
            style: TextStyles.caption.copyWith(color: palette.gray),
          ),
          if (name.meaning.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.only(
                top: AppSpacing.s6.h,
                bottom: AppSpacing.s2.h,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  'المعنى',
                  style: TextStyles.titleMedium.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ),
            ),
            UmmahCard(
              child: SelectableText(
                name.meaning,
                textDirection: TextDirection.ltr,
                style: TextStyles.bodyMedium.copyWith(
                  height: 1.7,
                  color: palette.primaryText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      constraints: BoxConstraints(
        minWidth: AppSizes.chip.r,
        minHeight: AppSizes.chip.r,
      ),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s3.w),
      decoration: ShapeDecoration(
        color: palette.onHeader.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            toArabicDigits('$number'),
            style: TextStyles.titleMedium.copyWith(
              color: palette.onHeader,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
