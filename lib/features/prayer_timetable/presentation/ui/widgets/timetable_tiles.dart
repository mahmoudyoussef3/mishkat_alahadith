import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_navigation.dart';

/// The ways from the timetable home to the month and Ramadan tables.
///
/// The Ramadan table (إمساكية رمضان) is hidden for this release: its tile is
/// commented out below, while its screen, route and DI stay in place.
class TimetableTiles extends StatelessWidget {
  const TimetableTiles({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: UmmahGradientTile(
            title: 'الجدول الشهري',
            subtitle: 'مواقيت كل أيام الشهر',
            icon: Icons.calendar_month_rounded,
            tint: UmmahTint.ocean,
            onTap:
                () => openFromTimetableHome(context, PrayerTimetableRoutes.month),
          ),
        ),
        // HIDDEN FOR THIS RELEASE — uncomment (and the screenutil import
        // above) to bring the Ramadan table back.
        // SizedBox(width: 12.w),
        // Expanded(
        //   child: UmmahGradientTile(
        //     title: 'إمساكية رمضان',
        //     subtitle: 'السحور والإفطار يوماً بيوم',
        //     icon: Icons.nightlight_round,
        //     tint: UmmahTint.gold,
        //     onTap:
        //         () => openFromTimetableHome(
        //           context,
        //           PrayerTimetableRoutes.ramadan,
        //         ),
        //   ),
        // ),
      ],
    );
  }
}
