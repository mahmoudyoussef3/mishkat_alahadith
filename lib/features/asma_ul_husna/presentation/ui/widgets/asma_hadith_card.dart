import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_home/asma_home_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/helpers/asma_labels.dart';

/// The hadith on the reward of learning the 99 names, once they load.
class AsmaHadithCard extends StatelessWidget {
  const AsmaHadithCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AsmaHomeCubit, AsmaHomeState, String?>(
      selector:
          (state) => switch (state) {
            AsmaHomeLoaded(:final asma) when asma.hadith.isNotEmpty =>
              asma.hadith,
            _ => null,
          },
      builder: (context, hadith) {
        if (hadith == null) return const SizedBox.shrink();
        final palette = AppPaletteOverride.of(context);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter.w,
            AppSpacing.s6.h,
            AppSpacing.gutter.w,
            0,
          ),
          child: UmmahCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.format_quote_rounded,
                      size: 20.r,
                      color: palette.secondaryText,
                    ),
                    SizedBox(width: AppSpacing.s2.w),
                    Semantics(
                      header: true,
                      child: Text(
                        'فضل الأسماء الحسنى',
                        style: TextStyles.titleMedium.copyWith(
                          color: palette.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.s3.h),
                Text(
                  '«$asmaHadithArabic»',
                  textAlign: TextAlign.center,
                  style: TextStyles.readingMedium.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                Text(
                  'متفق عليه',
                  textAlign: TextAlign.center,
                  style: TextStyles.caption.copyWith(color: palette.gray),
                ),
                Divider(height: 24.h, color: palette.border),
                Text(
                  hadith,
                  textDirection: TextDirection.ltr,
                  style: TextStyles.bodySmall.copyWith(
                    height: 1.6,
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
