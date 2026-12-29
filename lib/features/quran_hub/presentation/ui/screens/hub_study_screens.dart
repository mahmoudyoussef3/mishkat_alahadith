import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/hub_reading.dart';
import '../../../domain/entities/hub_study.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/common/hub_load.dart';
import '../../logic/study/surah_tafsir_reader_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/hub_visuals.dart';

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
                          style: TextStyles.caption.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                      );
                    }
                    final verse = data.verses[index - 1];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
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
                                HubNumberBadge(number: verse.ayah),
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
                            Text(
                              verse.text,
                              textAlign: TextAlign.justify,
                              style: TextStyles.readingMedium.copyWith(
                                color: palette.primaryText,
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
/// portion.
///
/// Expects [JuzReaderCubit], opened on the juz, from its route.
class JuzScreen extends StatelessWidget {
  const JuzScreen({super.key});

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
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: AppBadge(
                                icon: Icons.bookmark_rounded,
                                label: verse.surahName ?? 'سورة',
                                background:
                                    AppPaletteOverride.of(context).goldSoft,
                                foreground:
                                    AppPaletteOverride.of(context).goldInk,
                              ),
                            ),
                          ),
                        _JuzVerse(verse: verse),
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
  const _JuzVerse({required this.verse});

  final HubVerse verse;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: UmmahCard(
        onTap:
            () =>
                HubNavigation.openAyah(context, verse.surahNumber, verse.ayah),
        child: QuranVerseText(text: verse.arabic, ayahNumber: verse.ayah),
      ),
    );
  }
}
