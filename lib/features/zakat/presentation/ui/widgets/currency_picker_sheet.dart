import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_sheet_header.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_currencies.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';

/// Lets the user pick one of the common currencies; resolves to its code,
/// or null when dismissed.
Future<String?> showCurrencyPicker(
  BuildContext context, {
  required String selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CurrencyPicker(selected: selected),
  );
}

class _CurrencyPicker extends StatelessWidget {
  const _CurrencyPicker({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const UmmahSheetHeader(title: 'اختر العملة'),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.only(bottom: AppSpacing.s6.h),
                itemCount: ZakatCurrencies.common.length,
                itemBuilder: (context, index) {
                  final code = ZakatCurrencies.common[index];
                  final isSelected = code == selected;
                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: palette.primarySoft,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutter.w,
                    ),
                    minTileHeight: 60.h,
                    title: Text(
                      ZakatCurrencyNames.name(code),
                      style: TextStyles.bodyLarge.copyWith(
                        color: palette.primaryText,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    subtitle: Text(
                      code,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                    trailing:
                        isSelected
                            ? Icon(
                              Icons.check_rounded,
                              size: AppSizes.icon.r,
                              color: palette.purpleText,
                            )
                            : null,
                    onTap: () => Navigator.of(context).pop(code),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
