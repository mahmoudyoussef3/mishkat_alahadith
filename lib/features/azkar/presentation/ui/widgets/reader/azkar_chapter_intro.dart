import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/features/azkar/domain/entities/azkar_category.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_reader/azkar_reader_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/helpers/azkar_ui_helpers.dart';

/// The chapter's source and size above its azkar, with a way to start it
/// over once begun. The title itself is in the toolbar.
class AzkarChapterIntro extends StatelessWidget {
  const AzkarChapterIntro({super.key, required this.category});

  final AzkarCategory category;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s1.w,
        0,
        0,
        AppSpacing.s3.h,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.touchTarget.h),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$kHisnAlMuslim · '
                '${arabicCount(category.azkar.length, ArabicNoun.zikr)}',
                style: TextStyles.caption.copyWith(
                  fontSize: 13.sp,
                  color: palette.secondaryText,
                ),
              ),
            ),
            BlocSelector<AzkarReaderCubit, AzkarReaderState, bool>(
              selector:
                  (state) =>
                      state is AzkarReaderLoaded && state.progress.isStarted,
              builder:
                  (context, started) =>
                      started
                          ? TextButton.icon(
                            onPressed:
                                context.read<AzkarReaderCubit>().resetAll,
                            icon: Icon(Icons.restart_alt_rounded, size: 18.r),
                            label: Text(
                              'البدء من جديد',
                              style: TextStyles.actionLabel.copyWith(
                                color: palette.purpleText,
                              ),
                            ),
                          )
                          : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown under the last zikr once every zikr in the chapter is done.
class AzkarCompletionCard extends StatelessWidget {
  const AzkarCompletionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AzkarReaderCubit, AzkarReaderState, bool>(
      selector:
          (state) => state is AzkarReaderLoaded && state.progress.isComplete,
      builder:
          (context, complete) => AnimatedSize(
            duration: AppMotion.base,
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child:
                complete ? const _CompletionContent() : const SizedBox.shrink(),
          ),
    );
  }
}

class _CompletionContent extends StatelessWidget {
  const _CompletionContent();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return HeroSurface(
      child: Column(
        children: [
          Icon(Icons.verified_outlined, size: 40.r, color: palette.onHeader),
          SizedBox(height: AppSpacing.s2.h),
          Text(
            'أتممت أذكار هذا الباب',
            textAlign: TextAlign.center,
            style: TextStyles.sectionTitle.copyWith(color: palette.onHeader),
          ),
          SizedBox(height: AppSpacing.s1.h),
          Text(
            'تقبّل الله منك، وجعلها في ميزان حسناتك.',
            textAlign: TextAlign.center,
            style: TextStyles.bodyMedium.copyWith(color: palette.onHeaderMuted),
          ),
          SizedBox(height: AppSpacing.s4.h),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.onHeader,
                    foregroundColor: palette.heroBackground,
                  ),
                  onPressed: context.read<AzkarReaderCubit>().resetAll,
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('البدء من جديد'),
                ),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.onHeader,
                    side: BorderSide(
                      color: palette.onHeaderMuted.withValues(alpha: 0.5),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('رجوع'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
