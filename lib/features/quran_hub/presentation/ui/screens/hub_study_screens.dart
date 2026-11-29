import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/hub_reading.dart';
import '../../../domain/entities/hub_study.dart';
import '../../../domain/services/tajweed_markup.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/common/hub_load.dart';
import '../../logic/study/surah_tafsir_reader_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/hub_visuals.dart';
import 'ayah_study_screen.dart';

/// A whole surah's tafsir from one source (`GET /api/tafsir`,
/// `/api/tafsir/{key}/surah/{n}`).
///
/// Expects [SurahTafsirReaderCubit] and [QuranCatalogCubit] from its route.
class HubSurahTafsirScreen extends StatelessWidget {
  const HubSurahTafsirScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<SurahTafsirReaderCubit>();
    final surah = context.select<SurahTafsirReaderCubit, int>(
      (c) => c.state.surah,
    );
    final name = context.select<QuranCatalogCubit, String?>(
      (c) => c.state.dataOrNull?.surah(surah)?.nameArabic,
    );
    return UmmahScreen(
      title: name == null ? 'التفسير' : 'تفسير سورة $name',
      headerBottom: BlocSelector<
        SurahTafsirReaderCubit,
        SurahTafsirReaderState,
        (HubLoad<List<TafsirSource>>, TafsirSource?)
      >(
        selector: (state) => (state.sources, state.selected),
        builder:
            (context, value) => switch (value.$1) {
              HubLoaded(:final data) => SizedBox(
                height: 36.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: data.length,
                  separatorBuilder: (_, __) => SizedBox(width: 6.w),
                  itemBuilder:
                      (context, index) => FilterPill(
                        label: data[index].name,
                        selected: data[index] == value.$2,
                        onTap: () => cubit.select(data[index]),
                      ),
                ),
              ),
              _ => const SizedBox.shrink(),
            },
      ),
      slivers: [
        BlocBuilder<SurahTafsirReaderCubit, SurahTafsirReaderState>(
          builder: (context, state) {
            if (state.sources case HubLoadFailed(:final message)) {
              return UmmahErrorSliver(message: message, onRetry: cubit.retry);
            }
            return switch (state.tafsir) {
              HubLoaded(:final data) => SliverPadding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                sliver: SliverList.builder(
                  itemCount: data.verses.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: Text(
                          '${data.source.name} — ${data.source.author}',
                          textDirection:
                              data.source.isArabic
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                          style: TextStyles.caption.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                      );
                    }
                    final verse = data.verses[index - 1];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: UmmahCard(
                        onTap:
                            () => HubNavigation.openAyah(
                              context,
                              data.surah,
                              verse.ayah,
                            ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                UmmahNumberBadge(number: verse.ayah, size: 32.r),
                                SizedBox(width: 8.w),
                                Text(
                                  ayahLabel(verse.ayah),
                                  style: TextStyles.labelLarge.copyWith(
                                    color: palette.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            if (data.source.isArabic)
                              Text(
                                verse.text,
                                textAlign: TextAlign.justify,
                                style: TextStyles.readingMedium.copyWith(
                                  color: palette.primaryText,
                                ),
                              )
                            else
                              LatinText(
                                verse.text,
                                style: TextStyles.bodyMedium.copyWith(
                                  color: palette.primaryText,
                                  height: 1.7,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              HubLoadFailed(:final message) => UmmahErrorSliver(
                message: message,
                onRetry: cubit.retry,
              ),
              HubLoading() => const UmmahLoadingSliver(itemHeight: 120),
            };
          },
        ),
      ],
    );
  }
}

/// A juz read verse by verse (`GET /api/quran/juz/{n}`), for a daily
/// portion, with the translation the reader picks.
///
/// Expects [JuzReaderCubit], opened on the juz, from its route.
class JuzScreen extends StatefulWidget {
  const JuzScreen({super.key});

  @override
  State<JuzScreen> createState() => _JuzScreenState();
}

class _JuzScreenState extends State<JuzScreen> {
  QuranTranslation _translation = QuranTranslation.sahihInternational;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<JuzReaderCubit>();
    return BlocBuilder<JuzReaderCubit, HubLoad<JuzReading>>(
      builder: (context, state) {
        final juz = cubit.juz;
        return UmmahScreen(
          title: 'الجزء ${toArabicDigits('$juz')}',
          subtitle: switch (state) {
            HubLoaded(:final data) =>
              '${toArabicDigits('${data.verses.length}')} آية',
            _ => null,
          },
          actions: [
            PopupMenuButton<QuranTranslation>(
              tooltip: 'الترجمة',
              icon: const Icon(Icons.translate_rounded),
              initialValue: _translation,
              onSelected: (value) => setState(() => _translation = value),
              itemBuilder:
                  (_) => [
                    for (final t in QuranTranslation.values)
                      PopupMenuItem(value: t, child: Text(t.label)),
                  ],
            ),
          ],
          headerBottom: SizedBox(
            height: 36.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 30,
              separatorBuilder: (_, __) => SizedBox(width: 6.w),
              itemBuilder:
                  (context, index) => FilterPill(
                    label: toArabicDigits('${index + 1}'),
                    selected: juz == index + 1,
                    onTap: () => cubit.open(index + 1),
                  ),
            ),
          ),
          slivers: [
            switch (state) {
              HubLoaded(:final data) => SliverPadding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                sliver: SliverList.builder(
                  itemCount: data.verses.length,
                  itemBuilder: (context, index) {
                    final verse = data.verses[index];
                    final startsSurah =
                        index == 0 ||
                        data.verses[index - 1].surahNumber != verse.surahNumber;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (startsSurah)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            child: UmmahChip(
                              icon: Icons.bookmark_rounded,
                              label: verse.surahName ?? 'سورة',
                            ),
                          ),
                        _JuzVerse(verse: verse, translation: _translation),
                      ],
                    );
                  },
                ),
              ),
              HubLoadFailed(:final message) => UmmahErrorSliver(
                message: message,
                onRetry: cubit.load,
              ),
              HubLoading() => const UmmahLoadingSliver(itemHeight: 120),
            },
          ],
        );
      },
    );
  }
}

class _JuzVerse extends StatelessWidget {
  const _JuzVerse({required this.verse, required this.translation});

  final HubVerse verse;
  final QuranTranslation translation;

  @override
  Widget build(BuildContext context) {
    final text = verse.translationIn(translation);
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: UmmahCard(
        onTap:
            () => HubNavigation.openAyah(context, verse.surahNumber, verse.ayah),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            QuranVerseText(text: verse.arabic, ayahNumber: verse.ayah),
            if (text != null) ...[
              SizedBox(height: 8.h),
              LatinText(text, rtl: translation.rtl),
            ],
          ],
        ),
      ),
    );
  }
}

/// A Madina mushaf page laid out line by line from its words
/// (`GET /api/quran/page/{n}`), each rule of tajweed in colour.
///
/// Expects [MushafPageCubit], opened on the page, from its route.
class MushafPageScreen extends StatelessWidget {
  const MushafPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<MushafPageCubit>();
    return BlocBuilder<MushafPageCubit, HubLoad<MushafPageWords>>(
      builder: (context, state) {
        final page = cubit.page;
        return UmmahScreen(
          title: 'صفحة ${toArabicDigits('$page')}',
          subtitle: 'مصحف المدينة · ${toArabicDigits('604')} صفحة',
          actions: [
            AppIconButton(
              tooltip: 'الصفحة السابقة',
              icon: Icons.chevron_right_rounded,
              onPressed: page > 1 ? cubit.previousPage : null,
            ),
            AppIconButton(
              tooltip: 'الصفحة التالية',
              icon: Icons.chevron_left_rounded,
              onPressed:
                  page < MushafPageCubit.pageCount ? cubit.nextPage : null,
            ),
          ],
          slivers: [
            switch (state.dataOrNull) {
              final words? => SliverPadding(
                padding: EdgeInsets.all(16.r),
                sliver: SliverToBoxAdapter(
                  child: GestureDetector(
                    // Right to left: a swipe to the right turns forward.
                    onHorizontalDragEnd: (details) {
                      final v = details.primaryVelocity ?? 0;
                      if (v > 300) cubit.nextPage();
                      if (v < -300) cubit.previousPage();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 18.h,
                      ),
                      decoration: BoxDecoration(
                        color: palette.cardBackground,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: palette.featuredBorder),
                      ),
                      child: Column(
                        children: [
                          for (final (_, line) in words.lines)
                            _MushafLine(words: line),
                          SizedBox(height: 12.h),
                          const TajweedLegend(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              null => switch (state) {
                HubLoadFailed(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: cubit.load,
                ),
                _ => const UmmahLoadingSliver(count: 1, itemHeight: 520),
              },
            },
          ],
        );
      },
    );
  }
}

class _MushafLine extends StatelessWidget {
  const _MushafLine({required this.words});

  final List<MushafWord> words;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ink = palette.primaryText;
    final base = QuranTextStyles.mushafText(color: ink, size: 22.sp);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text.rich(
          TextSpan(
            style: base,
            children: [
              for (final word in words) ...[
                if (word.isAyahEnd)
                  TextSpan(
                    text: '﴿${word.text}﴾',
                    style: TextStyle(color: palette.primaryGold),
                  )
                else
                  for (final run in TajweedMarkup.parse(word.tajweedText))
                    TextSpan(
                      text: run.text,
                      style:
                          run.rule == null
                              ? null
                              : TextStyle(
                                color: tajweedColor(
                                  TajweedMarkup.familyOf(run.rule),
                                  palette,
                                  ink,
                                ),
                              ),
                    ),
                const TextSpan(text: ' '),
              ],
            ],
          ),
          textDirection: TextDirection.rtl,
          maxLines: 1,
        ),
      ),
    );
  }
}

/// A whole surah word by word (`GET /api/quran/words/{surah}`).
///
/// Expects [SurahWordsCubit], opened on the surah, and [QuranCatalogCubit]
/// from its route.
class SurahWordsScreen extends StatelessWidget {
  const SurahWordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<SurahWordsCubit>();
    return BlocBuilder<SurahWordsCubit, HubLoad<SurahWords>>(
      builder: (context, state) {
        final surahNumber = state.dataOrNull?.surah;
        final name = context.select<QuranCatalogCubit, String?>(
          (c) => c.state.dataOrNull?.surah(surahNumber)?.nameArabic,
        );
        return UmmahScreen(
          title: name == null ? 'كلمة بكلمة' : 'سورة $name كلمة بكلمة',
          subtitle: 'النطق والمعنى لكل كلمة',
          slivers: [
            switch (state) {
              HubLoaded(:final data) => SliverPadding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                sliver: SliverList.builder(
                  itemCount: data.verses.length,
                  itemBuilder: (context, index) {
                    final verse = data.verses[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 14.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              UmmahNumberBadge(number: verse.ayah, size: 30.r),
                              SizedBox(width: 8.w),
                              Text(
                                ayahLabel(verse.ayah),
                                style: TextStyles.labelLarge.copyWith(
                                  color: palette.secondaryText,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed:
                                    () => HubNavigation.openAyah(
                                      context,
                                      verse.surah,
                                      verse.ayah,
                                    ),
                                child: const Text('تدبّر'),
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: [
                              for (final word in verse.words)
                                WordCard(word: word),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              HubLoadFailed(:final message) => UmmahErrorSliver(
                message: message,
                onRetry: cubit.load,
              ),
              HubLoading() => const UmmahLoadingSliver(itemHeight: 110),
            },
          ],
        );
      },
    );
  }
}
