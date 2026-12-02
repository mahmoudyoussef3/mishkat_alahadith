import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

import 'home_action_section.dart';
import 'home_prayer_strip.dart';

/// The Muslim's daily tools: adhkar, duas, the qiblah and prayer times, with
/// the rest of the tools behind "عرض الكل".
class HomeToolsSection extends StatelessWidget {
  const HomeToolsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeActionSection(
      title: 'أدوات المسلم',
      subtitle: 'الأذكار · الأدعية · القبلة · المواقيت',
      actionLabel: 'عرض الكل',
      onAction: () => context.pushNamed(Routes.islamicTools),
      actions: [
        HomeActionTile(
          icon: Icons.volunteer_activism_rounded,
          label: 'الأذكار',
          foreground: ColorsManager.purpleText,
          background: ColorsManager.primarySoft,
          onTap: () => context.pushNamed(Routes.azkarScreen),
        ),
        HomeActionTile(
          icon: Icons.front_hand_rounded,
          label: 'الأدعية',
          foreground: ColorsManager.primaryGold,
          background: ColorsManager.goldSoft,
          onTap: () => context.pushNamed(Routes.duasHome),
        ),
        HomeActionTile(
          icon: Icons.explore_rounded,
          label: 'القبلة',
          foreground: ColorsManager.success,
          background: ColorsManager.successSoft,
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
