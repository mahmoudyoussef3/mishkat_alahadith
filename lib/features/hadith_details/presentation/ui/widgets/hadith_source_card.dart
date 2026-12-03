import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// One labelled fact about where a hadith comes from.
class HadithSourceRow {
  const HadithSourceRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

/// "المصدر": the book, author and chapter a hadith is recorded in. Rows
/// with no value are left out; with none at all, nothing is shown.
class HadithSourceCard extends StatelessWidget {
  const HadithSourceCard({super.key, required this.rows});

  final List<HadithSourceRow> rows;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final visible = rows.where((row) => row.value.trim().isNotEmpty).toList();
    if (visible.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            'المصدر',
            style: TextStyles.caption.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(height: 8.h),
        DecoratedBox(
          decoration: AppSurfaces.card(palette, shadow: false),
          child: Column(
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) Divider(height: 1, color: palette.border),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        visible[i].icon,
                        size: 20.r,
                        color: palette.secondaryText,
                      ),
                      SizedBox(width: 12.w),
                      SizedBox(
                        width: 88.w,
                        child: Text(
                          visible[i].label,
                          style: TextStyles.bodyMedium.copyWith(
                            color: palette.gray,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          visible[i].value,
                          style: TextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: palette.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
