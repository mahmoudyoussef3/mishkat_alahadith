import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/monthly_timetable/monthly_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_labels.dart';

/// The month shown, with steps to the months either side.
class MonthNavigator extends StatelessWidget {
  const MonthNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<
      MonthlyTimetableCubit,
      MonthlyTimetableState,
      ({int year, int month})
    >(
      selector: (state) => (year: state.year, month: state.month),
      builder: (context, shown) {
        final cubit = context.read<MonthlyTimetableCubit>();
        return Row(
          children: [
            AppIconButton(
              icon: Icons.navigate_before_rounded,
              tooltip: 'الشهر السابق',
              onPressed: cubit.showPreviousMonth,
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    TimetableLabels.month(shown.year, shown.month),
                    style: TextStyles.titleMedium.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!cubit.isOnCurrentMonth)
                    InkWell(
                      onTap: cubit.showCurrentMonth,
                      borderRadius: BorderRadius.circular(AppRadius.sm.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        child: Text(
                          'العودة إلى الشهر الحالي',
                          style: TextStyles.caption.copyWith(
                            color: palette.purpleText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            AppIconButton(
              icon: Icons.navigate_next_rounded,
              tooltip: 'الشهر التالي',
              onPressed: cubit.showNextMonth,
            ),
          ],
        );
      },
    );
  }
}
