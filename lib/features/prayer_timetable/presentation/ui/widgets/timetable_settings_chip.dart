import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_labels.dart';

/// The calculation method and madhab in use, as a pill that opens the
/// settings.
class TimetableSettingsChip extends StatelessWidget {
  const TimetableSettingsChip({
    super.key,
    required this.settings,
    required this.onTap,
  });

  final TimetableSettings settings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final label =
        '${TimetableLabels.method(settings.method)} · '
        '${TimetableLabels.madhab(settings.madhab)}';
    return Semantics(
      button: true,
      label: 'طريقة الحساب: $label. اضغط للتغيير',
      excludeSemantics: true,
      child: Material(
        color: palette.cardBackground,
        shape: StadiumBorder(side: BorderSide(color: palette.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.tune_rounded, size: 16.r, color: palette.purpleText),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.labelSmall.copyWith(
                      color: palette.purpleText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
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
    );
  }
}
