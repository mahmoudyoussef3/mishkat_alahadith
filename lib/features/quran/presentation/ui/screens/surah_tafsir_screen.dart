import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/dashed_divider.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_commentary.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_edition.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_metrics.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/surah_tafsir/surah_tafsir_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/quran_cloud_labels.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/common/edition_picker_sheet.dart';
import 'package:mushaf_text/mushaf_text.dart' show toArabicNumerals;

/// Where the reader asked to go in the mushaf from the tafsir.
typedef TafsirReaderTarget = ({int page, int ayahId, int surahNumber});

/// A surah's tafsir read straight through: each ayah from the bundled
/// mushaf, its tafsir from the service, a page at a time.
///
/// Opened over the mushaf, «اقرأ في المصحف» returns to it at the ayah.
class SurahTafsirScreen extends StatelessWidget {
  const SurahTafsirScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppPaletteOverride.of(context).secondaryBackground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const _Header(),
              Expanded(
                child: BlocBuilder<SurahTafsirCubit, SurahTafsirState>(
                  builder:
                      (context, state) => switch (state) {
                        SurahTafsirLoading() => const SingleChildScrollView(
                          physics: NeverScrollableScrollPhysics(),
                          child: Padding(
                            padding: EdgeInsets.only(top: 16),
                            child: UmmahLoadingList(count: 4, itemHeight: 180),
                          ),
                        ),
                        SurahTafsirFailure(:final message) => ListView(
                          padding: EdgeInsets.only(top: 24.h),
                          children: [
                            StateMessage.error(
                              message: message,
                              onRetry: context.read<SurahTafsirCubit>().retry,
                            ),
                          ],
                        ),
                        SurahTafsirLoaded() => _TafsirList(state: state),
                      },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahTafsirCubit, SurahTafsirState>(
      buildWhen:
          (previous, current) =>
              _titles(previous) != _titles(current) ||
              previous.settings != current.settings,
      builder: (context, state) {
        final (title, subtitle) = _titles(state);
        return DetailHeader(
          title: title,
          subtitle: subtitle,
          actions: [
            AppIconButton(
              tooltip: 'اختيار التفسير',
              icon: Icons.menu_book_rounded,
              onPressed: () => _pickTafsir(context, state.settings.tafsirId),
            ),
          ],
        );
      },
    );
  }

  static (String, String?) _titles(SurahTafsirState state) => switch (state) {
    SurahTafsirLoaded(:final surah, :final ayahs) => (
      'تفسير سورة ${surah.nameArabic}',
      ayahs.firstOrNull?.commentary.tafsir?.edition.name,
    ),
    _ => ('التفسير', null),
  };

  Future<void> _pickTafsir(BuildContext context, String current) {
    final cubit = context.read<SurahTafsirCubit>();
    return pickEdition(
      context,
      type: QuranEditionType.tafsir,
      selectedId: current,
      apply: cubit.setTafsir,
    );
  }
}

class _TafsirList extends StatelessWidget {
  final SurahTafsirLoaded state;

  const _TafsirList({required this.state});

  @override
  Widget build(BuildContext context) {
    final ayahs = state.ayahs;
    final lead = state.startsMidway ? 1 : 0;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
      itemCount: lead + ayahs.length + 1,
      separatorBuilder: (_, __) => SizedBox(height: 12.h),
      itemBuilder: (context, i) {
        if (i < lead) return _MidwayBanner(startAyah: state.startAyah);
        final index = i - lead;
        if (index < ayahs.length) return _CommentedAyahCard(item: ayahs[index]);
        return _Footer(state: state);
      },
    );
  }
}

class _MidwayBanner extends StatelessWidget {
  final int startAyah;

  const _MidwayBanner({required this.startAyah});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 4.h, 8.w, 4.h),
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'من الآية ${toArabicNumerals(startAyah)}',
              style: TextStyles.labelLarge.copyWith(color: palette.purpleText),
            ),
          ),
          TextButton(
            onPressed: context.read<SurahTafsirCubit>().showFromStart,
            child: const Text('من أول السورة'),
          ),
        ],
      ),
    );
  }
}

class _CommentedAyahCard extends StatelessWidget {
  final CommentedAyah item;

  const _CommentedAyahCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ayah = item.ayah;
    final tafsir = item.commentary.tafsir;
    final body = TextStyles.explanationBody.copyWith(
      color: palette.primaryText,
    );
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppBadge(
                label: 'الآية ${toArabicNumerals(ayah.number)}',
                background: palette.goldSoft,
                foreground: palette.goldInk,
              ),
              SizedBox(width: 8.w),
              Text(
                'ص ${toArabicNumerals(ayah.page)}',
                style: TextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: palette.gray,
                ),
              ),
              const Spacer(),
              AppIconButton(
                tooltip: 'اقرأ في المصحف',
                icon: Icons.chrome_reader_mode_outlined,
                variant: AppIconButtonVariant.ghost,
                size: 36.r,
                onPressed:
                    () => Navigator.of(context).pop<TafsirReaderTarget>((
                      page: ayah.page,
                      ayahId: ayah.id,
                      surahNumber: ayah.surahNumber,
                    )),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            ayah.text,
            textAlign: TextAlign.center,
            style: QuranTextStyles.mushafText(
              color: palette.primaryText,
              size: 22.sp,
            ),
          ),
          SizedBox(height: 12.h),
          const DashedDivider(),
          SizedBox(height: 12.h),
          if (tafsir == null)
            Text(
              'لا يتوفر تفسير لهذه الآية في هذا الإصدار',
              style: TextStyles.caption.copyWith(color: palette.secondaryText),
            )
          else
            Text(
              tafsir.text,
              textDirection: editionDirection(tafsir.edition),
              style: body,
            ),
        ],
      ),
    );
  }
}

/// More ayahs loading, a failed page to retry, or the surah's end.
class _Footer extends StatelessWidget {
  final SurahTafsirLoaded state;

  const _Footer({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SurahTafsirCubit>();
    final failure = state.loadMoreFailure;
    if (failure != null) {
      return StateMessage.error(message: failure, onRetry: cubit.loadMore);
    }
    if (state.hasMore) {
      // Reached the end of what is loaded: fetch the next page.
      if (!state.isLoadingMore) {
        WidgetsBinding.instance.addPostFrameCallback((_) => cubit.loadMore());
      }
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    final next = state.surah.number + 1;
    return Column(
      children: [
        SizedBox(height: 8.h),
        Text(
          'انتهى تفسير سورة ${state.surah.nameArabic}',
          textAlign: TextAlign.center,
          style: TextStyles.chipLabel.copyWith(
            color: AppPaletteOverride.of(context).secondaryText,
          ),
        ),
        if (next <= QuranMetrics.surahCount)
          TextButton.icon(
            onPressed: () => cubit.load(next),
            // Mirrors itself: points left in Arabic, the way reading goes.
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('تفسير السورة التالية'),
          ),
      ],
    );
  }
}
