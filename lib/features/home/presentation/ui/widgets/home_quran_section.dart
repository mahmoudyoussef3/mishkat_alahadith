import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/home/mushaf_entry_card.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/home/quran_shortcuts.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/ui/widgets/home_wird_card.dart';

/// Home’s Quran entry points and optional daily progress.
class HomeQuranSection extends StatelessWidget {
  const HomeQuranSection({super.key, this.showDailyProgress = false});

  final bool showDailyProgress;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
      ),
      color: palette.cardBackground,
      
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(14.w, 10.h, 14.w, 12.h),
        decoration: AppSurfaces.card(
          palette,
          radius: AppRadius.lg.r,
          shadow: false,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const MushafEntryCard(route: Routes.quranScreen),
            SizedBox(height: 2.h),
            const Material(
              type: MaterialType.transparency,
              child: QuranShortcuts(),
            ),
            if (showDailyProgress) ...[
              Divider(height: 12.h, color: palette.border),
              const HomeWirdCard(embedded: true),
            ],
          ],
        ),
      ),
    );
  }
}
