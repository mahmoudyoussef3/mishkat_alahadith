import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/features/azkar/domain/entities/azkar_day_progress.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_home/azkar_home_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/helpers/azkar_home_actions.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/helpers/azkar_ui_helpers.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/widgets/common/azkar_progress_badge.dart';

/// The chapters said every day, four to a row, each ringed with today's
/// progress.
class AzkarDailyGrid extends StatelessWidget {
  const AzkarDailyGrid({super.key});

  static const int _perRow = 4;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AzkarHomeCubit, AzkarHomeState>(
      buildWhen:
          (previous, current) =>
              previous is! AzkarHomeLoaded ||
              current is! AzkarHomeLoaded ||
              previous.progress != current.progress,
      builder: (context, state) {
        if (state is! AzkarHomeLoaded) return const SizedBox.shrink();
        final tiles = [
          for (final shortcut in kDailyAzkarShortcuts)
            if (state.categoryById(shortcut.categoryId) case final category?)
              _DailyTile(
                shortcut: shortcut,
                progress: state.progressOf(category),
              ),
        ];
        return Column(
          children: [
            for (var start = 0; start < tiles.length; start += _perRow)
              Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.s3.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = start; i < start + _perRow; i++)
                      Expanded(
                        child: i < tiles.length ? tiles[i] : const SizedBox(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DailyTile extends StatelessWidget {
  const _DailyTile({required this.shortcut, required this.progress});

  final AzkarShortcut shortcut;
  final AzkarCategoryProgress progress;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: true,
      label: shortcut.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => openAzkarReader(context, categoryId: shortcut.categoryId),
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.s1.h,
            horizontal: 2.w,
          ),
          child: Column(
            children: [
              AzkarProgressBadge(
                progress: progress,
                icon: shortcut.icon,
                size: 60.r,
              ),
              SizedBox(height: AppSpacing.s2.h),
              Text(
                shortcut.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.chipLabel.copyWith(
                  color: palette.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
