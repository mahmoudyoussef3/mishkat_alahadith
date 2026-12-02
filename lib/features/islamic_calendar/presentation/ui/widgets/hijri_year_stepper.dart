import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';

import '../../logic/hijri_months/hijri_months_cubit.dart';

/// Steps the months screen from one Hijri year to the next.
class HijriYearStepper extends StatelessWidget {
  const HijriYearStepper({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<HijriMonthsCubit>();
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: BlocSelector<
        HijriMonthsCubit,
        HijriMonthsState,
        ({int? year, int? currentYear, bool back, bool forward})
      >(
        selector:
            (state) => (
              year: state.year,
              currentYear: state.today?.year,
              back: state.canGoBack,
              forward: state.canGoForward,
            ),
        builder: (context, view) {
          final year = view.year;
          final currentYear = view.currentYear;
          return Row(
            children: [
              AppIconButton(
                tooltip: 'السنة السابقة',
                icon: Icons.chevron_left_rounded,
                onPressed: view.back ? cubit.previousYear : null,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      year == null ? '…' : '${toArabicDigits('$year')} هـ',
                      style: TextStyles.sectionTitle.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                    if (currentYear != null && year != currentYear)
                      GestureDetector(
                        onTap: () => cubit.showYear(currentYear),
                        child: Text(
                          'العودة إلى السنة الحالية',
                          style: TextStyles.actionLabel.copyWith(
                            fontSize: 12.sp,
                            color: palette.purpleText,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              AppIconButton(
                tooltip: 'السنة التالية',
                icon: Icons.chevron_right_rounded,
                onPressed: view.forward ? cubit.nextYear : null,
              ),
            ],
          );
        },
      ),
    );
  }
}
