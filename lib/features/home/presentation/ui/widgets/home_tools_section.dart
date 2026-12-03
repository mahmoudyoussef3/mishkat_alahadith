import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

import 'home_action_section.dart';
import 'home_prayer_strip.dart';

/// The Muslim's daily tools: adhkar, the qiblah and prayer times, with
/// the rest of the tools behind "عرض الكل".
class HomeToolsSection extends StatelessWidget {
  const HomeToolsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeActionSection(
      title: 'أدوات المسلم',
      subtitle: 'الأذكار · القبلة · المواقيت',
      actionLabel: 'عرض الكل',
      onAction: () => context.pushNamed(Routes.islamicTools),
      actions: [
        HomeActionTile(
          icon: Icons.volunteer_activism_outlined,
          label: 'الأذكار',
          foreground: ColorsManager.purpleText,
          background: ColorsManager.primarySoft,
          onTap: () => context.pushNamed(Routes.azkarScreen),
        ),
        HomeActionTile(
          icon: Icons.explore_outlined,
          label: 'القبلة',
          foreground: ColorsManager.purpleText,
          background: ColorsManager.primarySoft,
          onTap: () => context.pushNamed(Routes.qiblahFinder),
        ),
        HomeActionTile(
          icon: Icons.schedule_rounded,
          label: 'المواقيت',
          foreground: ColorsManager.purpleText,
          background: ColorsManager.primarySoft,
          onTap: () => openPrayerTimesFromHome(context),
        ),
      ],
    );
  }
}
