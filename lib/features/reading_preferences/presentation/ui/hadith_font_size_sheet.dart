import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/font_size_stepper.dart';
import 'package:mishkat_almasabih/features/reading_preferences/domain/entities/hadith_font_scale.dart';
import 'package:mishkat_almasabih/features/reading_preferences/presentation/logic/hadith_font_scale_cubit.dart';
import 'package:mishkat_almasabih/features/reading_preferences/presentation/ui/hadith_text.dart';

extension HadithFontScaleLabel on HadithFontScale {
  String get label => switch (this) {
    HadithFontScale.small => 'صغير',
    HadithFontScale.medium => 'متوسط',
    HadithFontScale.large => 'كبير',
    HadithFontScale.extraLarge => 'كبير جداً',
  };

  /// Short form for the segmented control.
  String get shortLabel => switch (this) {
    HadithFontScale.extraLarge => 'أكبر',
    _ => label,
  };
}

/// Lets the reader pick the hadith text size, with a live preview.
Future<void> showHadithFontSizeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder:
        (_) => const Directionality(
          textDirection: TextDirection.rtl,
          child: _HadithFontSizeSheet(),
        ),
  );
}

class _HadithFontSizeSheet extends StatelessWidget {
  const _HadithFontSizeSheet();

  static const _sample =
      '«إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى»';

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter.w,
          0,
          AppSpacing.gutter.w,
          AppSpacing.s4.h,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'حجم خط الحديث',
                style: TextStyles.sectionTitle.copyWith(
                  color: palette.primaryText,
                ),
              ),
            ),
            Text(
              'يُطبَّق على نصوص الأحاديث في جميع الشاشات',
              style: TextStyles.caption.copyWith(
                fontSize: 13.sp,
                color: palette.gray,
              ),
            ),
            SizedBox(height: AppSpacing.s5.h),
            Container(
              padding: EdgeInsets.all(AppSpacing.s4.r),
              decoration: BoxDecoration(
                color: palette.secondaryBackground,
                borderRadius: BorderRadius.circular(AppRadius.md.r),
              ),
              child: AnimatedSize(
                duration: AppMotion.base,
                curve: AppMotion.curve,
                alignment: Alignment.topCenter,
                child: HadithText(
                  _sample,
                  style: TextStyles.hadithPreview.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.s5.h),
            BlocBuilder<HadithFontScaleCubit, HadithFontScale>(
              builder: (context, scale) {
                return FontSizeStepper(
                  labels: [
                    for (final option in HadithFontScale.values)
                      option.shortLabel,
                  ],
                  selectedIndex: scale.index,
                  onChanged:
                      (index) => context.read<HadithFontScaleCubit>().select(
                        HadithFontScale.values[index],
                      ),
                );
              },
            ),
            SizedBox(height: AppSpacing.s5.h),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('تم'),
            ),
          ],
        ),
      ),
    );
  }
}
