import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// The Quran shortcuts shared by Home and the Quran hub.
class QuranShortcuts extends StatelessWidget {
  const QuranShortcuts({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _HubShortcut(
            icon: Icons.headphones_rounded,
            label: 'القرّاء',
            route: Routes.quranHubReciters,
          ),
        ),
        Expanded(
          child: _HubShortcut(
            icon: Icons.search_rounded,
            label: 'بحث الآيات',
            route: Routes.quranSearch,
          ),
        ),
        Expanded(
          child: _HubShortcut(
            icon: Icons.school_outlined,
            label: 'التجويد',
            route: Routes.tajweedGuide,
          ),
        ),
      ],
    );
  }
}

class _HubShortcut extends StatelessWidget {
  const _HubShortcut({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm.r),
      onTap: () => context.pushNamed(route),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.touchTarget.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20.r, color: palette.purpleText),
              SizedBox(height: 4.h),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyles.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
