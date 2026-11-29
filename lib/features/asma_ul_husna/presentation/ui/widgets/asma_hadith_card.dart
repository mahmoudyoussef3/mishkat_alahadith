import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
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
          padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 0),
          child: UmmahCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.format_quote_rounded,
                      size: 22.r,
                      color: palette.goldInk,
                    ),
                    SizedBox(width: 8.w),
                    Semantics(
                      header: true,
                      child: Text(
                        'فضل الأسماء الحسنى',
                        style: TextStyles.sectionTitle.copyWith(
                          fontSize: 15.sp,
                          color: palette.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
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
                  style: TextStyles.caption.copyWith(
                    color: palette.goldInk,
                    fontWeight: FontWeight.w700,
                  ),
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
