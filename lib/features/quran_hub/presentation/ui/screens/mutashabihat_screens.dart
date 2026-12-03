import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/hub_study.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/common/hub_load.dart';
import '../../logic/study/mutashabihat_cubits.dart';
import '../models/quran_hub_args.dart';
import '../widgets/hub_visuals.dart';
import 'ayah_study_screen.dart';

/// Revision for the huffaz (`GET /api/quran/mutashabihat`, `/random`): what
/// the dataset holds, a "which verse is it?" card, and the surahs to browse.
///
/// Expects [MutashabihatHomeCubit] and [QuranCatalogCubit] from its route.
class MutashabihatScreen extends StatelessWidget {
  const MutashabihatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MutashabihatHomeCubit>();
    return UmmahScreen(
      title: 'المتشابهات',
      subtitle: 'آيات يكثر الخلط بينها عند الحفظ',
      onRefresh: cubit.load,
      slivers: [
        SliverToBoxAdapter(
          child: BlocSelector<
            MutashabihatHomeCubit,
            MutashabihatHomeState,
            HubLoad<MutashabihatOverview>
          >(
            selector: (state) => state.overview,
            builder:
                (context, overview) => switch (overview) {
                  HubLoaded(:final data) => _Overview(overview: data),
                  _ => const SizedBox.shrink(),
                },
          ),
        ),
        const SliverToBoxAdapter(child: _QuizCard()),
        BlocBuilder<QuranCatalogCubit, HubLoad<QuranCatalog>>(
          builder:
              (context, state) => switch (state) {
                HubLoaded(:final data) => SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: UmmahSection(
                        title: 'تصفّح حسب السورة',
                        child: const SizedBox.shrink(),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      sliver: SliverList.builder(
                        itemCount: data.surahs.length,
                        itemBuilder: (context, index) {
                          final surah = data.surahs[index];
                          return UmmahListTile(
                            onTap:
                                () => Navigator.of(context).pushNamed(
                                  Routes.quranHubSurahMutashabihat,
                                  arguments: SurahStudyArgs(surah.number),
                                ),
                            leading: HubNumberBadge(number: surah.number),
                            title: 'سورة ${surah.nameArabic}',
                            titleStyle: TextStyles.arabicTitle.copyWith(
                              fontSize: 18.sp,
                              color: AppPaletteOverride.of(context).primaryText,
                            ),
                            subtitle: surahSubtitle(surah),
                            trailing: const Icon(Icons.chevron_right_rounded),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                HubLoadFailed(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: context.read<QuranCatalogCubit>().load,
                ),
                HubLoading() => const UmmahLoadingSliver(),
              },
        ),
      ],
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.overview});

  final MutashabihatOverview overview;

  @override
  Widget build(BuildContext context) {
    final stats = [
      (overview.totalEntries, 'آية لها نظائر'),
      (overview.totalPairs, 'زوجاً متشابهاً'),
      (overview.surahsInvolved, 'سورة'),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Row(
        children: [
          for (final (value, label) in stats)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: UmmahCard(
                  padding: EdgeInsets.symmetric(
                    vertical: 12.h,
                    horizontal: 8.w,
                  ),
                  child: Column(
                    children: [
                      Text(
                        toArabicDigits('$value'),
                        style: TextStyles.sectionTitle.copyWith(
                          color: AppPaletteOverride.of(context).primaryText,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A random verse; its similar verses stay hidden until the reader has
/// tried to recall them.
class _QuizCard extends StatelessWidget {
  const _QuizCard();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<MutashabihatHomeCubit>();
    return BlocBuilder<MutashabihatHomeCubit, MutashabihatHomeState>(
      buildWhen: (a, b) => a.card != b.card || a.revealed != b.revealed,
      builder: (context, state) {
        final entry = state.card.dataOrNull;
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
          child: UmmahCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.psychology_alt_rounded,
                      size: 22.r,
                      color: palette.primaryGold,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'اختبر حفظك',
                        style: TextStyles.titleLarge.copyWith(
                          color: palette.primaryText,
                        ),
                      ),
                    ),
                    AppIconButton(
                      tooltip: 'بطاقة أخرى',
                      icon: Icons.shuffle_rounded,
                      variant: AppIconButtonVariant.ghost,
                      onPressed:
                          state.card is HubLoading ? null : cubit.drawCard,
                    ),
                  ],
                ),
                if (state.card case HubLoadFailed(:final message))
                  StateMessage.error(message: message, onRetry: cubit.drawCard)
                else if (entry == null)
                  Container(
                    height: 96.h,
                    margin: EdgeInsets.only(top: 8.h),
                    decoration: BoxDecoration(
                      color: palette.shimmerBase,
                      borderRadius: BorderRadius.circular(AppRadius.md.r),
                    ),
                  )
                else ...[
                  Text(
                    'سورة ${entry.verse.surahNameArabic} · ${ayahLabel(entry.verse.ayah)}',
                    style: TextStyles.caption.copyWith(color: palette.gray),
                  ),
                  SizedBox(height: 8.h),
                  QuranVerseText(
                    text: entry.verse.arabic,
                    size: 22.sp,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  if (!state.revealed)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'تشبهها ${toArabicDigits('${entry.similar.length}')} آية أو أكثر في مواضع أخرى. هل تتذكرها؟',
                          textAlign: TextAlign.center,
                          style: TextStyles.bodyMedium.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        FilledButton.icon(
                          onPressed: cubit.reveal,
                          icon: const Icon(Icons.visibility_rounded),
                          label: const Text('إظهار الآيات المتشابهة'),
                        ),
                      ],
                    )
                  else
                    for (final verse in entry.similar)
                      Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: palette.secondaryBackground,
                          borderRadius: BorderRadius.circular(AppRadius.md.r),
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'سورة ${verse.surahNameArabic} · ${ayahLabel(verse.ayah)}',
                              style: TextStyles.caption.copyWith(
                                color: palette.goldInk,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            QuranVerseText(text: verse.arabic, size: 20.sp),
                          ],
                        ),
                      ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One surah's similar verses, page by page
/// (`GET /api/quran/mutashabihat/{surah}`).
///
/// Expects [SurahMutashabihatCubit], opened on the surah, from its route.
class SurahMutashabihatScreen extends StatelessWidget {
  const SurahMutashabihatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SurahMutashabihatCubit>();
    return UmmahScreen(
      title: 'متشابهات السورة',
      slivers: [
        BlocBuilder<SurahMutashabihatCubit, SurahMutashabihatState>(
          builder:
              (context, state) => switch (state) {
                SurahMutashabihatLoading() => const UmmahLoadingSliver(
                  itemHeight: 160,
                ),
                SurahMutashabihatFailure(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: cubit.retry,
                ),
                SurahMutashabihatReady(:final entries) when entries.isEmpty =>
                  const UmmahEmptySliver(
                    icon: Icons.verified_rounded,
                    title: 'لا توجد متشابهات معروفة في هذه السورة',
                  ),
                final SurahMutashabihatReady ready => SliverPadding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                  sliver: SliverList.builder(
                    itemCount: ready.entries.length + 1,
                    itemBuilder: (context, index) {
                      if (index == ready.entries.length) {
                        return _Footer(ready: ready, onMore: cubit.loadMore);
                      }
                      if (index >= ready.entries.length - 3) {
                        // Near the end: fetch the next page ahead.
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => cubit.loadMore(),
                        );
                      }
                      return _EntryCard(entry: ready.entries[index]);
                    },
                  ),
                ),
              },
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});

  final MutashabihEntry entry;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: UmmahCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                HubNumberBadge(number: entry.verse.ayah),
                SizedBox(width: 8.w),
                Text(
                  ayahLabel(entry.verse.ayah),
                  style: TextStyles.titleSmall.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                const Spacer(),
                AppBadge(
                  icon: Icons.compare_arrows_rounded,
                  label: '${toArabicDigits('${entry.similar.length}')} نظير',
                  background: palette.goldSoft,
                  foreground: palette.goldInk,
                ),
              ],
            ),
            SizedBox(height: 8.h),
            QuranVerseText(text: entry.verse.arabic, size: 22.sp),
            Divider(height: 24.h, color: palette.border),
            for (final verse in entry.similar) SimilarVerseCard(verse: verse),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.ready, required this.onMore});

  final SurahMutashabihatReady ready;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    if (ready.loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final error = ready.moreError;
    if (error != null) {
      return TextButton.icon(
        onPressed: onMore,
        icon: const Icon(Icons.refresh_rounded),
        label: Text('$error — إعادة المحاولة'),
      );
    }
    return const SizedBox.shrink();
  }
}
