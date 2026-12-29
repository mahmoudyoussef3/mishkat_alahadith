import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/hub_listening.dart';
import '../../../domain/entities/hub_reading.dart';
import '../../../domain/entities/hub_study.dart';
import '../../../domain/services/tajweed_markup.dart';
import '../../logic/common/hub_load.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import '../../logic/study/ayah_study_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../models/quran_hub_args.dart';
import '../widgets/hub_visuals.dart';

/// One ayah studied in depth (`GET /api/quran/surah/{s}/ayah/{a}`): every
/// tafsir (`/api/tafsir/all/…`), the verses it resembles
/// (`/api/quran/mutashabihat/{s}/{a}`) and every reciter's recitation
/// (`/api/quran/audio/{s}/{a}`).
///
/// Expects [AyahStudyCubit], opened on the ayah, from its route.
class AyahStudyScreen extends StatefulWidget {
  const AyahStudyScreen({super.key});

  @override
  State<AyahStudyScreen> createState() => _AyahStudyScreenState();
}

class _AyahStudyScreenState extends State<AyahStudyScreen> {
  AyahStudySection _section = AyahStudySection.tafsir;

  static const _labels = {
    AyahStudySection.tafsir: ('التفسير', Icons.menu_book_rounded),
    AyahStudySection.similar: ('المتشابهات', Icons.compare_arrows_rounded),
    AyahStudySection.reciters: ('القرّاء', Icons.record_voice_over_rounded),
  };

  @override
  void initState() {
    super.initState();
    // The first section shows on arrival, so it loads with the ayah.
    context.read<AyahStudyCubit>().openSection(_section);
  }

  void _open(AyahStudySection section) {
    setState(() => _section = section);
    context.read<AyahStudyCubit>().openSection(section);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AyahStudyCubit>();
    final key = context.select<AyahStudyCubit, (int, int)>(
      (c) => (c.state.surah, c.state.ayah),
    );
    final (surah, ayah) = key;
    return UmmahScreen(
      title: 'تدبّر الآية',
      subtitle: ayahLabel(ayah),
      actions: [
        AppIconButton(
          tooltip: 'الآية السابقة',
          icon: Icons.chevron_left_rounded,
          onPressed: ayah > 1 ? () => _move(surah, ayah - 1) : null,
        ),
        AppIconButton(
          tooltip: 'الآية التالية',
          icon: Icons.chevron_right_rounded,
          onPressed: () => _move(surah, ayah + 1),
        ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child:
              BlocSelector<AyahStudyCubit, AyahStudyState, HubLoad<AyahDetail>>(
                selector: (state) => state.detail,
                builder:
                    (context, detail) => switch (detail) {
                      HubLoaded(:final data) => _AyahHeader(detail: data),
                      HubLoadFailed(:final message) => StateMessage.error(
                        message: message,
                        onRetry: cubit.retryDetail,
                      ),
                      HubLoading() => const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: UmmahLoadingList(count: 1, itemHeight: 180),
                      ),
                    },
              ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 52.h,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              children: [
                for (final entry in _labels.entries)
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: 8.w),
                    child: ChoiceChip(
                      avatar: Icon(entry.value.$2, size: 16.r),
                      label: Text(entry.value.$1),
                      selected: _section == entry.key,
                      onSelected: (_) => _open(entry.key),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: BlocBuilder<AyahStudyCubit, AyahStudyState>(
            builder:
                (context, state) => switch (_section) {
                  AyahStudySection.tafsir => _Section(
                    load: state.tafsir,
                    onRetry: () => cubit.openSection(_section, force: true),
                    builder:
                        (tafsir) => _Tafsir(tafsir: tafsir, surah: state.surah),
                  ),
                  AyahStudySection.similar => _Section(
                    load: state.similar,
                    onRetry: () => cubit.openSection(_section, force: true),
                    builder: (entry) => _Similar(entry: entry),
                  ),
                  AyahStudySection.reciters => _Section(
                    load: state.reciters,
                    onRetry: () => cubit.openSection(_section, force: true),
                    builder:
                        (audio) => _Reciters(
                          audio: audio,
                          detail: state.detail.dataOrNull,
                        ),
                  ),
                },
          ),
        ),
      ],
    );
  }

  void _move(int surah, int ayah) {
    Navigator.of(context).pushReplacementNamed(
      Routes.quranHubAyah,
      arguments: AyahStudyArgs(surah, ayah),
    );
  }
}

class _AyahHeader extends StatelessWidget {
  const _AyahHeader({required this.detail});

  final AyahDetail detail;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final reference =
        'سورة ${detail.surahNameArabic} · ${ayahLabel(detail.verse.ayah)}';
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: UmmahCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppBadge(
                  label: detail.verse.verseKey,
                  icon: Icons.tag_rounded,
                  background: palette.goldSoft,
                  foreground: palette.goldInk,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    reference,
                    style: TextStyles.labelLarge.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ),
                if (detail.verse.page case final page?)
                  IconButton(
                    tooltip: 'فتح في المصحف',
                    onPressed:
                        () => HubNavigation.openReader(
                          context,
                          page: page,
                          surah: detail.surahNumber,
                        ),
                    icon: const Icon(Icons.open_in_new_rounded),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            QuranVerseText(
              text: detail.verse.arabic,
              size: 26.sp,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed:
                      () => UmmahShare.copy(
                        context,
                        '${TajweedMarkup.strip(detail.verse.arabic)}\n﴿$reference﴾',
                      ),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('نسخ'),
                ),
                TextButton.icon(
                  onPressed:
                      () => UmmahShare.share(
                        '${TajweedMarkup.strip(detail.verse.arabic)}\n\n'
                        '﴿$reference﴾',
                      ),
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('مشاركة'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A section's load drawn as a sliver: loading, failed, or [builder].
class _Section<T> extends StatelessWidget {
  const _Section({
    required this.load,
    required this.onRetry,
    required this.builder,
  });

  final HubLoad<T>? load;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => switch (load) {
    HubLoaded<T>(:final data) => builder(data),
    HubLoadFailed<T>(:final message) => UmmahErrorSliver(
      message: message,
      onRetry: onRetry,
    ),
    _ => const UmmahLoadingSliver(count: 3, itemHeight: 90),
  };
}

class _Tafsir extends StatelessWidget {
  const _Tafsir({required this.tafsir, required this.surah});

  final List<AyahTafsir> tafsir;
  final int surah;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    if (tafsir.isEmpty) {
      return const UmmahEmptySliver(title: 'لا يتوفر تفسير لهذه الآية');
    }
    return SliverList.builder(
      itemCount: tafsir.length,
      itemBuilder: (context, index) {
        final item = tafsir[index];
        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: UmmahCard(
            child: Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: index == 0,
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                title: Text(
                  item.source.name,
                  style: TextStyles.titleSmall.copyWith(
                    color: palette.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  item.source.author,
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
                children: [
                  Text(
                    item.text,
                    textAlign: TextAlign.justify,
                    style: TextStyles.readingMedium.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed:
                          () => Navigator.of(context).pushNamed(
                            Routes.quranHubTafsir,
                            arguments: SurahStudyArgs(
                              surah,
                              sourceKey: item.source.key,
                            ),
                          ),
                      child: const Text('تفسير السورة كاملة'),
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
}

class _Similar extends StatelessWidget {
  const _Similar({required this.entry});

  final MutashabihEntry? entry;

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    if (entry == null || entry.similar.isEmpty) {
      return const UmmahEmptySliver(
        icon: Icons.verified_rounded,
        title: 'لا توجد آيات متشابهة معروفة',
        subtitle: 'ليست كل الآيات لها نظائر يكثر الخلط بينها',
      );
    }
    return SliverList.builder(
      itemCount: entry.similar.length,
      itemBuilder:
          (context, index) => SimilarVerseCard(verse: entry.similar[index]),
    );
  }
}

/// A verse similar to the one studied, opening its own study page.
class SimilarVerseCard extends StatelessWidget {
  const SimilarVerseCard({super.key, required this.verse});

  final SimilarVerse verse;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: UmmahCard(
        onTap: () => HubNavigation.openAyah(context, verse.surah, verse.ayah),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppBadge(
                  label: verse.verseKey,
                  icon: Icons.tag_rounded,
                  background: palette.goldSoft,
                  foreground: palette.goldInk,
                ),
                SizedBox(width: 8.w),
                Text(
                  'سورة ${verse.surahNameArabic} · ${ayahLabel(verse.ayah)}',
                  style: TextStyles.labelLarge.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            QuranVerseText(text: verse.arabic, size: 21.sp),
          ],
        ),
      ),
    );
  }
}

class _Reciters extends StatelessWidget {
  const _Reciters({required this.audio, required this.detail});

  final List<ReciterAyahAudio> audio;
  final AyahDetail? detail;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    if (audio.isEmpty) {
      return const UmmahEmptySliver(title: 'لا تتوفر تلاوات لهذه الآية');
    }
    return SliverList.builder(
      itemCount: audio.length,
      itemBuilder: (context, index) {
        final item = audio[index];
        final reciter = HubReciter(
          id: item.reciterId,
          name: item.reciterName,
          nameArabic: item.reciterNameArabic,
          style: item.style,
        );
        return BlocSelector<QuranListenCubit, QuranListenState, bool>(
          selector:
              (state) =>
                  state is ListenActive &&
                  state.isPlaying &&
                  state.currentTrack.url == item.url,
          builder:
              (context, playing) => UmmahListTile(
                selected: playing,
                onTap: () => _play(context, reciter, item, playing),
                leading: ReciterAvatar(reciter: reciter, size: 44.r),
                title: item.displayName,
                subtitle:
                    item.style == ReciterStyle.mujawwad ? 'مجوّد' : 'مرتّل',
                trailing: Icon(
                  playing
                      ? Icons.pause_circle_filled_rounded
                      : Icons.play_circle_fill_rounded,
                  size: 34.r,
                  color: palette.purpleText,
                ),
              ),
        );
      },
    );
  }

  void _play(
    BuildContext context,
    HubReciter reciter,
    ReciterAyahAudio item,
    bool playing,
  ) {
    final listen = context.read<QuranListenCubit>();
    final detail = this.detail;
    if (playing) {
      listen.pause();
      return;
    }
    if (detail == null) return;
    listen.preview(
      ListenTrack(
        surahNumber: detail.surahNumber,
        surahNameArabic: detail.surahNameArabic,
        surahNameEnglish: detail.surahNameEnglish,
        reciter: reciter,
        url: item.url,
        ayah: detail.verse.ayah,
      ),
    );
  }
}
