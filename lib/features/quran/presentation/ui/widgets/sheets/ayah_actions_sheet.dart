import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/mushaf_palette.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/ayah_details.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/mushaf_reader_settings.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/ayah_commentary/ayah_commentary_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/ayah_details/ayah_details_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/mushaf_reader/mushaf_reader_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/quran_ui_helpers.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/common/quran_sheet.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/common/rule_swatch.dart';
import 'package:mushaf_text/mushaf_text.dart';

import 'ayah_commentary_section.dart';
import 'ayah_mutashabihat_section.dart';
import 'tajweed_rule_sheet.dart';

/// What the reader chose to do with the ayah; the screen carries it out.
sealed class AyahSheetIntent {
  const AyahSheetIntent();
}

final class CopyAyahIntent extends AyahSheetIntent {
  final AyahDetails details;

  const CopyAyahIntent(this.details);
}

final class ShareAyahIntent extends AyahSheetIntent {
  final AyahDetails details;

  const ShareAyahIntent(this.details);
}

final class ToggleAyahBookmarkIntent extends AyahSheetIntent {
  final AyahDetails details;

  const ToggleAyahBookmarkIntent(this.details);
}

final class FollowRuleIntent extends AyahSheetIntent {
  final String ruleKey;

  const FollowRuleIntent(this.ruleKey);
}

/// Recite from this ayah on.
final class ListenFromAyahIntent extends AyahSheetIntent {
  final AyahDetails details;

  const ListenFromAyahIntent(this.details);
}

/// Read the tafsir of the ayah's surah straight through, from this ayah.
final class ReadSurahTafsirIntent extends AyahSheetIntent {
  final AyahDetails details;

  const ReadSurahTafsirIntent(this.details);
}

Future<AyahSheetIntent?> showAyahActionsSheet(
  BuildContext context, {
  required MushafReaderCubit readerCubit,
  required int ayahId,
}) {
  final state = readerCubit.state;
  final tajweed = state is MushafReaderReady && state.settings.tajweedEnabled;
  final naturalMadd =
      state is MushafReaderReady && state.settings.naturalMaddEnabled;
  final fontScale =
      state is MushafReaderReady
          ? state.settings.fontScale
          : QuranFontScale.medium;

  return showQuranSheet<AyahSheetIntent>(
    context: context,
    initialChildSize: 0.72,
    maxChildSize: 0.95,
    builder:
        (context, controller) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create:
                  (_) =>
                      getIt<AyahDetailsCubit>()
                        ..load(ayahId, includeNaturalMadd: naturalMadd),
            ),
            // The commentary comes from the network: loaded beside the ayah,
            // which is on the device, so it never holds the ayah back.
            BlocProvider(
              create: (_) => getIt<AyahCommentaryCubit>()..load(ayahId),
            ),
            BlocProvider.value(value: readerCubit),
          ],
          child: BlocBuilder<AyahDetailsCubit, AyahDetailsState>(
            builder:
                (context, detailsState) => switch (detailsState) {
                  AyahDetailsLoading() => ListView(
                    controller: controller,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    children: const [QuranSheetHandle(), _AyahSkeleton()],
                  ),
                  AyahDetailsFailure(:final message) => ListView(
                    controller: controller,
                    children: [
                      const QuranSheetHandle(),
                      StateMessage.error(
                        message: message,
                        onRetry:
                            () => context.read<AyahDetailsCubit>().load(
                              ayahId,
                              includeNaturalMadd: naturalMadd,
                            ),
                      ),
                    ],
                  ),
                  AyahDetailsLoaded(:final details) => _AyahDetailsBody(
                    controller: controller,
                    details: details,
                    tajweedEnabled: tajweed,
                    fontScale: fontScale,
                  ),
                },
          ),
        ),
  );
}

class _AyahDetailsBody extends StatelessWidget {
  final ScrollController controller;
  final AyahDetails details;
  final bool tajweedEnabled;
  final QuranFontScale fontScale;

  const _AyahDetailsBody({
    required this.controller,
    required this.details,
    required this.tajweedEnabled,
    required this.fontScale,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ayah = details.ayah;
    final rules = [
      for (final key in details.ruleKeys)
        if (tajweedRuleOf(key) case final rule?) rule,
    ];

    return ListView(
      controller: controller,
      padding: EdgeInsetsDirectional.fromSTEB(
        16.w,
        0,
        16.w,
        20.h + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        const QuranSheetHandle(),
        QuranSheetHeader(
          title: 'سورة ${details.surah.nameArabic}',
          subtitle: [
            'الآية ${toArabicNumerals(ayah.number)}',
            juzTitle(ayah.juz),
            'الصفحة ${toArabicNumerals(ayah.page)}',
          ].join(' · '),
          trailing: AppIconButton(
            tooltip: 'إغلاق تفاصيل الآية',
            icon: Icons.close_rounded,
            size: 44,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: palette.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            children: [
              Text.rich(_ayahSpan(palette), textAlign: TextAlign.center),
              if (ayah.isSajdah) ...[
                SizedBox(height: 8.h),
                AppBadge(
                  label: '۩ موضع سجدة',
                  background: palette.goldSoft,
                  foreground: palette.goldInk,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: 12.h),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _SheetAction(
                  icon: Icons.headphones_rounded,
                  label: 'استماع',
                  semanticLabel: 'الاستماع من هذه الآية',
                  emphasized: true,
                  onTap:
                      () => Navigator.of(
                        context,
                      ).pop(ListenFromAyahIntent(details)),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(child: _BookmarkAction(details: details)),
              SizedBox(width: 8.w),
              Expanded(
                child: _SheetAction(
                  icon: Icons.content_copy_rounded,
                  label: 'نسخ',
                  onTap:
                      () => Navigator.of(context).pop(CopyAyahIntent(details)),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _SheetAction(
                  icon: Icons.share_rounded,
                  label: 'مشاركة',
                  onTap:
                      () => Navigator.of(context).pop(ShareAyahIntent(details)),
                ),
              ),
            ],
          ),
        ),
        AyahMutashabihatSection(surah: ayah.surahNumber, ayah: ayah.number),
        SizedBox(height: 24.h),
        AyahCommentarySection(
          onReadSurahTafsir:
              () => Navigator.of(context).pop(ReadSurahTafsirIntent(details)),
        ),
        if (rules.isNotEmpty) ...[
          SizedBox(height: 24.h),
          Semantics(
            header: true,
            child: Text(
              'أحكام التجويد في هذه الآية',
              style: TextStyles.titleLarge.copyWith(color: palette.primaryText),
            ),
          ),
          Text(
            'اضغط على حكم لشرحه وتتبّع مواضعه في الصفحة',
            style: TextStyles.caption.copyWith(color: palette.secondaryText),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final rule in rules)
                _RuleChip(rule: rule, onTap: () => _explain(context, rule)),
            ],
          ),
        ],
      ],
    );
  }

  /// The verse with its tajweed in colour when the reader has it switched on.
  TextSpan _ayahSpan(AppPalette palette) {
    final text = details.ayah.text;
    final base = QuranTextStyles.mushafText(
      color: palette.primaryText,
      size: quranFontSize(fontScale),
    );
    if (!tajweedEnabled) return TextSpan(text: text, style: base);
    final ruleColors = MushafPalette.of(palette);
    return styledRanges(
      text: text,
      base: base,
      ranges: [
        for (final segment in details.tajweed)
          if (tajweedRuleOf(segment.ruleKey) case final rule?)
            (
              start: segment.start,
              end: segment.end,
              style: TextStyle(color: ruleColors.tajweedColor(rule)),
            ),
      ],
    );
  }

  Future<void> _explain(BuildContext context, TajweedRule rule) async {
    final follow = await showTajweedRuleSheet(
      context,
      rule: rule,
      canFollow: true,
    );
    if (follow == true && context.mounted) {
      Navigator.of(context).pop(FollowRuleIntent(rule.name));
    }
  }
}

/// A full-width touch target within the ayah action row.
class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final bool emphasized;

  /// Read instead of [label] when the short label needs its context.
  final String? semanticLabel;

  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.emphasized = false,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final highlighted = active || emphasized;
    final ink = highlighted ? palette.purpleText : palette.primaryText;
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: highlighted ? palette.primarySoft : palette.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          side: BorderSide(
            color: highlighted ? Colors.transparent : palette.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20.r, color: ink),
                  SizedBox(height: 4.h),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookmarkAction extends StatelessWidget {
  final AyahDetails details;

  const _BookmarkAction({required this.details});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MushafReaderCubit, MushafReaderState, bool>(
      selector:
          (state) =>
              state is MushafReaderReady &&
              state.isAyahBookmarked(details.ayah.id),
      builder:
          (context, bookmarked) => _SheetAction(
            active: bookmarked,
            icon:
                bookmarked
                    ? Icons.bookmark_remove_rounded
                    : Icons.bookmark_add_outlined,
            label: bookmarked ? 'إزالة' : 'حفظ',
            semanticLabel: bookmarked ? 'إزالة علامة الآية' : 'حفظ الآية',
            onTap:
                () => Navigator.of(
                  context,
                ).pop(ToggleAyahBookmarkIntent(details)),
          ),
    );
  }
}

/// A tajweed rule in the ayah, drawn as a filter pill with the rule's
/// colour as a swatch.
class _RuleChip extends StatelessWidget {
  final TajweedRule rule;
  final VoidCallback onTap;

  const _RuleChip({required this.rule, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ruleColor = MushafPalette.of(palette).tajweedColor(rule);
    return Material(
      color: palette.cardBackground,
      shape: StadiumBorder(side: BorderSide(color: palette.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: AppSizes.chip.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RuleSwatch(color: ruleColor, size: 10),
              SizedBox(width: 8.w),
              Text(
                rule.label,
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

/// The ayah card and the action row as blocks while the ayah loads.
class _AyahSkeleton extends StatelessWidget {
  const _AyahSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    Widget block(double height, double radius) => Container(
      height: height,
      decoration: BoxDecoration(
        color: palette.shimmerBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return Semantics(
      label: 'جارٍ التحميل',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          block(28.h, AppRadius.sm.r),
          SizedBox(height: 16.h),
          block(140.h, AppRadius.lg.r),
          SizedBox(height: 12.h),
          block(60.h, AppRadius.md.r),
        ],
      ),
    );
  }
}
