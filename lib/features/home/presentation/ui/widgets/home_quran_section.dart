import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';

import 'home_action_section.dart';

/// The Quran's way in from Home: the mushaf, listening, search and the
/// tajweed guide. Where the reader stopped, and today's goals, are on the
/// wird card above.
class HomeQuranSection extends StatelessWidget {
  const HomeQuranSection({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeActionSection(
      title: 'القرآن الكريم',
      subtitle: 'اقرأ · استمع · تدبّر',
      actionLabel: 'المزيد',
      onAction: () => context.pushNamed(Routes.quranHub),
      actions: [
        HomeActionTile(
          icon: Icons.menu_book_rounded,
          label: 'المصحف',
          foreground: ColorsManager.primaryGold,
          background: ColorsManager.goldSoft,
          onTap: () => context.pushNamed(Routes.quranScreen),
        ),
        HomeActionTile(
          icon: Icons.headphones_rounded,
          label: 'الاستماع',
          foreground: ColorsManager.purpleText,
          background: ColorsManager.primarySoft,
          onTap: () => context.pushNamed(Routes.quranHub),
        ),
        HomeActionTile(
          icon: Icons.search_rounded,
          label: 'بحث الآيات',
          foreground: ColorsManager.success,
          background: ColorsManager.successSoft,
          onTap: () => context.pushNamed(Routes.quranSearch),
        ),
        HomeActionTile(
          icon: Icons.school_rounded,
          label: 'التجويد',
          foreground: ColorsManager.primaryGold,
          background: ColorsManager.goldSoft,
          onTap: () => context.pushNamed(Routes.tajweedGuide),
        ),
      ],
    );
  }
}
