import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/settings_group.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_sheet_header.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/entities/prayer_location.dart';

/// Lets the reader pick the city prayer times are calculated for, or use
/// the device's location.
Future<void> showPrayerLocationSheet(
  BuildContext context, {
  required PrayerLocation current,
  required ValueChanged<PrayerLocation> onSelected,
  required VoidCallback onUseCurrentLocation,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final palette = AppPaletteOverride.of(sheetContext);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const UmmahSheetHeader(
                  title: 'موقع المواقيت',
                  subtitle: 'تُحسب المواقيت والتنبيهات لهذا الموقع',
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.gutter.w,
                      AppSpacing.s1.h,
                      AppSpacing.gutter.w,
                      AppSpacing.s4.h,
                    ),
                    children: [
                      SettingsGroup(
                        title: 'تلقائي',
                        children: [
                          SettingsTile(
                            icon: Icons.my_location_outlined,
                            title: 'استخدم موقعي الحالي',
                            subtitle: 'يتطلب إذن الوصول إلى الموقع',
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              onUseCurrentLocation();
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.s6.h),
                      SettingsGroup(
                        title: 'المدن',
                        children: [
                          for (final city in PrayerLocation.egyptianCities)
                            SettingsTile(
                              icon: Icons.location_city_outlined,
                              iconBackground: palette.lightGray,
                              iconColor: palette.secondaryText,
                              title: city.cityName,
                              trailing:
                                  city.cityName == current.cityName
                                      ? Icon(
                                        Icons.check_circle_rounded,
                                        color: palette.purpleText,
                                        size: AppSizes.icon.r,
                                      )
                                      : const SizedBox.shrink(),
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                if (city.cityName != current.cityName) {
                                  onSelected(city);
                                }
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
