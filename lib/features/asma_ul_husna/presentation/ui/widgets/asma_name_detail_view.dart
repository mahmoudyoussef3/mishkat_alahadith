import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name_detail.dart';

/// One name in full: very large on the night panel between steps to the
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
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroSurface(
            padding: EdgeInsets.fromLTRB(14.w, 16.h, 14.w, 24.h),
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
                SizedBox(height: 18.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name.arabic,
                    textAlign: TextAlign.center,
                    style: TextStyles.arabicTitle.copyWith(
                      fontSize: 60.sp,
                      height: 1.5,
                      color: palette.goldBright,
                    ),
                  ),
                ),
                if (name.transliteration.isNotEmpty)
                  Text(
                    name.transliteration,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: TextStyles.titleLarge.copyWith(
                      color: ColorsManager.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (name.english.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    name.english,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: TextStyles.bodyLarge.copyWith(
                      color: ColorsManager.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'الاسم ${toArabicDigits('${name.number}')} من '
            '${toArabicDigits('${detail.total}')}',
            textAlign: TextAlign.center,
            style: TextStyles.caption.copyWith(
              color: palette.secondaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (name.meaning.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.only(top: 18.h, bottom: 8.h),
              child: Semantics(
                header: true,
                child: Text(
                  'المعنى',
                  style: TextStyles.sectionTitle.copyWith(
                    fontSize: 15.sp,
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
      width: 52.r,
      height: 52.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.goldBright.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.goldBright.withValues(alpha: 0.5)),
      ),
      child: Text(
        toArabicDigits('$number'),
        style: TextStyles.titleLarge.copyWith(
          color: palette.goldBright,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
