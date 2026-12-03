import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/features/azkar/domain/entities/azkar_audio.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_reader/azkar_reader_cubit.dart';

import 'azkar_audio_button.dart';
import 'azkar_settings_sheet.dart';

/// Stays above the azkar: back, the chapter's title over today's progress
/// through it, the chapter's recitation, the favourite star and the reading
/// settings, with a thin progress bar underneath.
class AzkarReaderToolbar extends StatelessWidget {
  const AzkarReaderToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s1.w,
        AppSpacing.s1.h,
        AppSpacing.s1.w,
        AppSpacing.s2.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconButton(
                tooltip: 'رجوع',
                icon: Icons.arrow_back_rounded,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              SizedBox(width: AppSpacing.s1.w),
              const Expanded(child: _Title()),
              const _Actions(),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s3.w,
              AppSpacing.s2.h,
              AppSpacing.s3.w,
              0,
            ),
            child: const _ProgressBar(),
          ),
        ],
      ),
    );
  }
}

typedef _ProgressSnapshot = ({int done, int total, double fraction});

_ProgressSnapshot? _progressOf(AzkarReaderState state) {
  if (state is! AzkarReaderLoaded) return null;
  final progress = state.progress;
  return (
    done: progress.completedAzkar,
    total: progress.totalAzkar,
    fraction: progress.fraction,
  );
}

/// The chapter's title over how many of its azkar are done today.
class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      AzkarReaderCubit,
      AzkarReaderState,
      ({String title, _ProgressSnapshot progress})?
    >(
      selector: (state) {
        final progress = _progressOf(state);
        if (state is! AzkarReaderLoaded || progress == null) return null;
        return (title: state.category.title, progress: progress);
      },
      builder: (context, data) {
        if (data == null) return const SizedBox.shrink();
        final palette = AppPaletteOverride.of(context);
        final progress = data.progress;
        final complete = progress.done == progress.total;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.titleLarge.copyWith(
                  height: 1.4,
                  color: palette.primaryText,
                ),
              ),
            ),
            Text(
              complete
                  ? 'أتممت الباب'
                  : '${toArabicDigits('${progress.done}')} من '
                      '${toArabicDigits('${progress.total}')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.caption.copyWith(
                color: complete ? palette.success : palette.gray,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Today's progress through the chapter: primary on the sunken track,
/// green once every zikr is said.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AzkarReaderCubit, AzkarReaderState, _ProgressSnapshot?>(
      selector: _progressOf,
      builder: (context, progress) {
        if (progress == null) return const SizedBox.shrink();
        final palette = AppPaletteOverride.of(context);
        final complete = progress.done == progress.total;
        return ClipRRect(
          borderRadius: BorderRadius.circular(2.r),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: progress.fraction),
            duration: AppMotion.base,
            curve: AppMotion.curve,
            builder:
                (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 4.h,
                  color: complete ? palette.success : palette.primaryPurple,
                  backgroundColor: palette.lightGray,
                ),
          ),
        );
      },
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AzkarReaderCubit, AzkarReaderState>(
      buildWhen:
          (previous, current) =>
              previous.runtimeType != current.runtimeType ||
              (previous is AzkarReaderLoaded &&
                  current is AzkarReaderLoaded &&
                  (previous.category != current.category ||
                      previous.isFavorite != current.isFavorite)),
      builder: (context, state) {
        if (state is! AzkarReaderLoaded) return const SizedBox.shrink();
        final chapterAudio = AzkarAudioTrack.ofCategory(state.category);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (chapterAudio != null) ...[
              AzkarAudioButton(
                track: chapterAudio,
                tooltip: 'الاستماع إلى الباب كاملاً',
                idleVariant: AppIconButtonVariant.plain,
              ),
            ],
            AppIconButton(
              tooltip:
                  state.isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
              icon:
                  state.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
              variant:
                  state.isFavorite
                      ? AppIconButtonVariant.tonal
                      : AppIconButtonVariant.plain,
              onPressed: () => _toggleFavorite(context),
            ),
            AppIconButton(
              tooltip: 'إعدادات القراءة',
              icon: Icons.tune_rounded,
              onPressed: () => showAzkarSettingsSheet(context),
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggleFavorite(BuildContext context) async {
    final isFavorite = await context.read<AzkarReaderCubit>().toggleFavorite();
    if (!context.mounted) return;
    switch (isFavorite) {
      case null:
        showErrorSnackbar(context, 'تعذر تحديث المفضلة، حاول مرة أخرى');
      case true:
        showInfoSnackbar(context, 'أُضيف الباب إلى المفضلة');
      case false:
        showInfoSnackbar(context, 'أُزيل الباب من المفضلة');
    }
  }
}
