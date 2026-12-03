import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/functions.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/features/azkar/domain/entities/azkar_audio.dart';
import 'package:mishkat_almasabih/features/azkar/domain/entities/azkar_category.dart';
import 'package:mishkat_almasabih/features/azkar/domain/entities/azkar_settings.dart';
import 'package:mishkat_almasabih/features/azkar/domain/entities/zikr.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_reader/azkar_reader_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/helpers/azkar_ui_helpers.dart';
import 'package:share_plus/share_plus.dart';

import 'azkar_audio_button.dart';
import 'zikr_counter_button.dart';

/// One zikr to read and count: the text in Amiri, what is left to say under
/// a hairline, and the large round counter. Tapping the card or its counter
/// counts one repetition; the card turns green once it is said as often as
/// asked. [onPrevious] and [onNext] move to the neighbouring azkar.
///
/// Only this card rebuilds as its own count changes.
class ZikrCard extends StatelessWidget {
  const ZikrCard({
    super.key,
    required this.category,
    required this.zikr,
    required this.position,
    required this.settings,
    this.onPrevious,
    this.onNext,
  });

  final AzkarCategory category;
  final Zikr zikr;

  /// Its place in the chapter, from 1.
  final int position;
  final AzkarSettings settings;

  /// Null on the first zikr.
  final VoidCallback? onPrevious;

  /// Null on the last zikr.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AzkarReaderCubit, AzkarReaderState, int>(
      selector:
          (state) => state is AzkarReaderLoaded ? state.countOf(zikr.id) : 0,
      builder: (context, said) {
        final palette = AppPaletteOverride.of(context);
        final done = said >= zikr.count;
        final audio = AzkarAudioTrack.ofZikr(category, zikr);
        void count() => _count(context);

        return Material(
          color: done ? palette.successSoft : palette.cardBackground,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            side: BorderSide(color: palette.border),
          ),
          child: InkWell(
            onTap: done ? null : count,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s5.w,
                AppSpacing.s2.h,
                AppSpacing.s2.w,
                AppSpacing.s5.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      AppBadge.tag(
                        '${toArabicDigits('$position')} / '
                        '${toArabicDigits('${category.azkar.length}')}',
                      ),
                      if (zikr.isRepeated) ...[
                        SizedBox(width: AppSpacing.s2.w),
                        AppBadge(
                          label: repetitionLabel(zikr.count),
                          icon: Icons.repeat_rounded,
                          background: palette.lightGray,
                          foreground: palette.secondaryText,
                        ),
                      ],
                      const Spacer(),
                      if (audio != null)
                        AzkarAudioButton(track: audio, tooltip: 'استماع للذكر'),
                      AppIconButton(
                        tooltip: 'نسخ',
                        icon: Icons.content_copy_outlined,
                        variant: AppIconButtonVariant.ghost,
                        onPressed: () => _copy(context),
                      ),
                      Builder(
                        builder:
                            (buttonContext) => AppIconButton(
                              tooltip: 'مشاركة',
                              icon: Icons.share_outlined,
                              variant: AppIconButtonVariant.ghost,
                              onPressed: () => _share(buttonContext),
                            ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: AppSpacing.s3.h,
                      end: AppSpacing.s3.w,
                    ),
                    child: Text(
                      zikr.text,
                      textAlign: TextAlign.center,
                      style: TextStyles.readingLarge.copyWith(
                        fontSize: 24.sp * settings.fontScale.factor,
                        color:
                            done ? palette.secondaryText : palette.primaryText,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: AppSpacing.s3.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: AppSpacing.s4.h),
                        Divider(height: 1, color: palette.border),
                        SizedBox(height: AppSpacing.s2.h),
                        Row(
                          children: [
                            Expanded(child: _Status(zikr: zikr, said: said)),
                            if (said > 0)
                              AppIconButton(
                                tooltip: 'إعادة عدّ هذا الذكر',
                                icon: Icons.restart_alt_rounded,
                                variant: AppIconButtonVariant.ghost,
                                onPressed:
                                    () => context
                                        .read<AzkarReaderCubit>()
                                        .resetZikr(zikr.id),
                              ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.s4.h),
                        Center(
                          child: ZikrCounterButton(
                            said: said,
                            count: zikr.count,
                            onPressed: done ? null : count,
                          ),
                        ),
                        SizedBox(height: AppSpacing.s6.h),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: onPrevious,
                                child: const Text('السابق'),
                              ),
                            ),
                            SizedBox(width: AppSpacing.s3.w),
                            Expanded(
                              child: FilledButton(
                                onPressed: onNext,
                                child: const Text('التالي'),
                              ),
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

  void _count(BuildContext context) {
    final outcome = context.read<AzkarReaderCubit>().count(zikr.id);
    if (!settings.hapticFeedback) return;
    switch (outcome) {
      case ZikrCountOutcome.counted:
        HapticFeedback.selectionClick();
      case ZikrCountOutcome.zikrCompleted:
        HapticFeedback.mediumImpact();
      case ZikrCountOutcome.categoryCompleted:
        HapticFeedback.heavyImpact();
      case ZikrCountOutcome.ignored:
        break;
    }
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: formatZikrForSharing(category, zikr)),
    );
    if (context.mounted) showInfoSnackbar(context, 'تم نسخ الذكر');
  }

  Future<void> _share(BuildContext context) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: formatZikrForSharing(category, zikr),
          subject: category.title,
          sharePositionOrigin: shareOriginOf(context),
        ),
      );
    } on PlatformException {
      if (context.mounted) showErrorSnackbar(context, 'تعذر مشاركة الذكر');
    }
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.zikr, required this.said});

  final Zikr zikr;
  final int said;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final done = said >= zikr.count;
    // The counter already shows "من N" once counting has started.
    final (title, subtitle) =
        done
            ? ('تمّ بحمد الله', null)
            : said == 0
            ? (
              zikr.isRepeated ? 'اضغط للعدّ' : 'اضغط بعد قراءته',
              zikr.isRepeated ? repetitionLabel(zikr.count) : null,
            )
            : ('بقي ${repetitionLabel(zikr.count - said)}', null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: done ? palette.success : palette.secondaryText,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle,
            style: TextStyles.caption.copyWith(color: palette.gray),
          ),
      ],
    );
  }
}
