import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_labels.dart';

/// Where the timetables are for, and that the location is set on the
/// app's prayer-times screen — prominently while the default stands in.
class LocationNotice extends StatelessWidget {
  const LocationNotice({
    super.key,
    required this.location,
    required this.onSetLocation,
  });

  final TimetableLocation location;
  final VoidCallback onSetLocation;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final city = location.cityName ?? TimetableLabels.unnamedLocation;

    if (location.isSaved) {
      return InkWell(
        onTap: onSetLocation,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
          child: Row(
            children: [
              Icon(
                Icons.place_outlined,
                size: 16.r,
                color: palette.secondaryText,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  'الموقع: $city — يمكنك تغييره من شاشة مواقيت الصلاة',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.goldSoft,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.primaryGold.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: palette.goldInk, size: 20.r),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تُعرض المواقيت لـ$city (الموقع الافتراضي). حدّد موقعك '
                  'من شاشة مواقيت الصلاة لتظهر مواقيت مدينتك.',
                  style: TextStyles.bodySmall.copyWith(
                    color: palette.primaryText,
                    height: 1.6,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: onSetLocation,
                    icon: Icon(
                      Icons.my_location_rounded,
                      size: 18.r,
                      color: palette.goldInk,
                    ),
                    label: Text(
                      'تحديد الموقع',
                      style: TextStyles.actionLabel.copyWith(
                        color: palette.goldInk,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
