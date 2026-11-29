import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/ramadan_timetable/ramadan_timetable_cubit.dart';

/// The Gregorian year whose Ramadan is shown, within the years the server
/// covers.
class RamadanYearStepper extends StatelessWidget {
  const RamadanYearStepper({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<RamadanTimetableCubit, RamadanTimetableState, int>(
      selector: (state) => state.year,
      builder: (context, year) {
        final cubit = context.read<RamadanTimetableCubit>();
        return Row(
          children: [
            AppIconButton(
              icon: Icons.navigate_before_rounded,
              tooltip: 'السنة السابقة',
              onPressed:
                  year > RamadanTimetableCubit.firstYear
                      ? () => cubit.showYear(year - 1)
                      : null,
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    'السنة الميلادية',
                    style: TextStyles.caption.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                  Text(
                    toArabicDigits('$year'),
                    style: TextStyles.titleMedium.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            AppIconButton(
              icon: Icons.navigate_next_rounded,
              tooltip: 'السنة التالية',
              onPressed:
                  year < RamadanTimetableCubit.lastYear
                      ? () => cubit.showYear(year + 1)
                      : null,
            ),
          ],
        );
      },
    );
  }
}
