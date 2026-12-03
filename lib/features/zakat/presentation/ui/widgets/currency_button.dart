import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_home/zakat_home_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/widgets/currency_picker_sheet.dart';

/// The chosen currency's code in a pill; opens the currency picker.
class CurrencyButton extends StatelessWidget {
  const CurrencyButton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<ZakatHomeCubit, ZakatHomeState, String>(
      selector: (state) => state.currency,
      builder: (context, currency) {
        return Tooltip(
          message: 'تغيير العملة',
          child: Semantics(
            button: true,
            label: 'العملة: ${ZakatCurrencyNames.name(currency)}',
            excludeSemantics: true,
            child: Material(
              color: palette.primarySoft,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _pick(context, currency),
                child: Container(
                  constraints: BoxConstraints(minHeight: AppSizes.chip.r),
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.s3.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currency,
                        style: TextStyles.chipLabel.copyWith(
                          color: palette.purpleText,
                        ),
                      ),
                      Icon(
                        Icons.expand_more_rounded,
                        size: 18.r,
                        color: palette.purpleText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pick(BuildContext context, String current) async {
    final cubit = context.read<ZakatHomeCubit>();
    final code = await showCurrencyPicker(context, selected: current);
    if (code != null && code != current) await cubit.changeCurrency(code);
  }
}
