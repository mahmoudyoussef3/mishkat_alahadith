import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/zakat/domain/entities/zakat_currencies.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/helpers/zakat_format.dart';

/// Lets the user pick one of the common currencies; resolves to its code,
/// or null when dismissed.
Future<String?> showCurrencyPicker(
  BuildContext context, {
  required String selected,
}) {
  final palette = AppPaletteOverride.of(context);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: palette.cardBackground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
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
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
              child: Semantics(
                header: true,
                child: Text(
                  'اختر العملة',
                  style: TextStyles.sectionTitle.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.only(bottom: 24.h),
                itemCount: ZakatCurrencies.common.length,
                itemBuilder: (context, index) {
                  final code = ZakatCurrencies.common[index];
                  final isSelected = code == selected;
                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: palette.primarySoft,
                    title: Text(
                      ZakatCurrencyNames.name(code),
                      style: TextStyles.bodyLarge.copyWith(
                        color: palette.primaryText,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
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
                              Icons.check_circle_rounded,
                              color: palette.primaryPurple,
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
