import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/hub_listening.dart';
import '../../../domain/entities/hub_reading.dart';
import '../../../domain/services/tajweed_markup.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import '../../logic/reader/surah_reader_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/hub_visuals.dart';
import '../widgets/reader/reader_settings_sheet.dart';

/// A surah read verse by verse (`GET /api/quran/surah/{n}`): the Arabic in
/// the chosen script, with a translation and transliteration, the ayah
/// being recited lit, and each ayah's actions.
///
/// Expects [SurahReaderCubit] (opened on the surah) and [QuranCatalogCubit]
/// from its route.
class SurahReaderScreen extends StatelessWidget {
  const SurahReaderScreen({super.key, required this.surahNumber, this.startAyah});

  final int surahNumber;
  final int? startAyah;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: palette.secondaryBackground,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<SurahReaderCubit, SurahReaderState>(
            builder:
                (context, state) => switch (state) {
                  SurahReaderReady(:final reading, :final preferences) ||
                  SurahReaderLoading(
                    previous: final reading?,
                    :final preferences,
                  ) => _ReaderBody(
                    reading: reading,
                    preferences: preferences,
                    startAyah: startAyah,
                    refreshing: state is SurahReaderLoading,
                  ),
                  SurahReaderLoading() => const Column(
                    children: [
                      _ReaderHeader(title: 'جارٍ التحميل…'),
                      Expanded(child: UmmahLoadingList(count: 5, itemHeight: 140)),
                    ],
                  ),
                  SurahReaderFailure(:final message) => Column(
                    children: [
                      const _ReaderHeader(title: 'تعذر فتح السورة'),
                      Expanded(
                        child: Center(
                          child: StateMessage.error(
                            message: message,
                            onRetry: context.read<SurahReaderCubit>().retry,
                          ),
                        ),
                      ),
                    ],
                  ),
                },
          ),
        ),
      ),
    );
  }
}

class _ReaderHeader extends StatelessWidget {
  const _ReaderHeader({required this.title, this.subtitle, this.actions = const []});

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final subtitle = this.subtitle;
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
      child: Row(
        children: [
          AppIconButton(
            tooltip: 'رجوع',
            icon: Icons.arrow_back_rounded,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.sectionTitle.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyles.caption.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
          for (final action in actions) ...[SizedBox(width: 8.w), action],
        ],
      ),
    );
  }
}

class _ReaderBody extends StatelessWidget {
  const _ReaderBody({
    required this.reading,
    required this.preferences,
    required this.startAyah,
    required this.refreshing,
  });

  final SurahReading reading;
  final ReadingPreferences preferences;
  final int? startAyah;
  final bool refreshing;

  static const Key _center = ValueKey('reader-center');

  @override
  Widget build(BuildContext context) {
    final surah = reading.surah;
    final verses = reading.verses;
    final startIndex =
        startAyah == null
            ? 0
            : verses.indexWhere((v) => v.ayah == startAyah).clamp(0, verses.length);
    final before = verses.sublist(0, startIndex);
    final after = verses.sublist(startIndex);

    return Column(
      children: [
        _ReaderHeader(
          title: 'سورة ${surah.nameArabic}',
          subtitle: surahSubtitle(surah),
          actions: [
            AppIconButton(
              tooltip: 'استماع للسورة',
              icon: Icons.headphones_rounded,
              variant: AppIconButtonVariant.tonal,
              onPressed: () => _listen(context),
            ),
            AppIconButton(
              tooltip: 'إعدادات القراءة',
              icon: Icons.tune_rounded,
              onPressed: () => showReaderSettingsSheet(context),
            ),
          ],
        ),
        if (refreshing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          // Opens at [startAyah]: the ayahs before it sit above the centre
          // sliver, built lazily as the reader scrolls up to them.
          child: CustomScrollView(
            center: _center,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                sliver: SliverList.builder(
                  itemCount: before.length + 1,
                  itemBuilder: (context, index) {
                    if (index == before.length) {
                      return _SurahBanner(reading: reading);
                    }
                    final verse = before[before.length - 1 - index];
                    return _VerseCard(
                      verse: verse,
                      reading: reading,
                      preferences: preferences,
                    );
                  },
                ),
              ),
              SliverPadding(
                key: _center,
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 40.h),
                sliver: SliverList.builder(
                  itemCount: after.length + (startIndex == 0 ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (startIndex == 0) {
                      if (index == 0) return _SurahBanner(reading: reading);
                      index--;
                    }
                    return _VerseCard(
                      verse: after[index],
                      reading: reading,
                      preferences: preferences,
                      marked: after[index].ayah == startAyah,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _listen(BuildContext context) {
    final catalog = context.read<QuranCatalogCubit>().state.dataOrNull;
    if (catalog == null) return;
    HubNavigation.play(context, catalog, reading.surah.number);
  }
}

class _SurahBanner extends StatelessWidget {
  const _SurahBanner({required this.reading});

  final SurahReading reading;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final surah = reading.surah;
    final showBasmala = surah.number != 1 && surah.number != 9;
    final tint =
        surah.revelationPlace == RevelationPlace.makkah
            ? UmmahTint.night
            : UmmahTint.emerald;
    final (start, end) = tint.colors(palette);
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.r),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [start, end],
        ),
      ),
      child: Column(
        children: [
          Text(
            'سورة ${surah.nameArabic}',
            style: TextStyles.arabicTitle.copyWith(
              fontSize: 30.sp,
              color: Colors.white,
            ),
          ),
          Text(
            '${surah.nameEnglish} · ${surah.nameTranslation}',
            textDirection: TextDirection.ltr,
            style: TextStyles.caption.copyWith(color: Colors.white70),
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 6.w,
            alignment: WrapAlignment.center,
            children: [
              UmmahChip(
                label: surahSubtitle(surah),
                background: Colors.white.withValues(alpha: 0.14),
                foreground: Colors.white,
              ),
              if (reading.script == QuranScript.tajweed)
                UmmahChip(
                  label: 'تجويد ملوّن',
                  background: palette.goldBright,
                  foreground: palette.onGoldBright,
                ),
            ],
          ),
          if (showBasmala) ...[
            SizedBox(height: 10.h),
            QuranVerseText(
              text: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
              color: palette.goldBright,
              size: 22.sp,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _VerseCard extends StatelessWidget {
  const _VerseCard({
    required this.verse,
    required this.reading,
    required this.preferences,
    this.marked = false,
  });

  final HubVerse verse;
  final SurahReading reading;
  final ReadingPreferences preferences;

  /// The ayah the reader was opened at.
  final bool marked;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final reciting = context.select<QuranListenCubit, bool>(
      (cubit) => switch (cubit.state) {
        ListenActive(:final currentTrack) =>
          currentTrack.surahNumber == verse.surahNumber &&
              currentTrack.ayah == verse.ayah,
        _ => false,
      },
    );
    final translation =
        preferences.showTranslation
            ? verse.translationIn(preferences.translation)
            : null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        color: reciting ? palette.primarySoft : palette.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color:
              reciting
                  ? palette.primaryPurple
                  : marked
                  ? palette.primaryGold
                  : palette.border,
          width: reciting || marked ? 1.4 : 1,
        ),
      ),
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              UmmahNumberBadge(
                number: verse.ayah,
                active: reciting,
                size: 34.r,
              ),
              const Spacer(),
              _VerseAction(
                icon: Icons.play_circle_outline_rounded,
                tooltip: 'استمع من هذه الآية',
                onTap: () => _playFromHere(context),
              ),
              _VerseAction(
                icon: Icons.auto_stories_rounded,
                tooltip: 'تدبّر الآية',
                onTap:
                    () => HubNavigation.openAyah(
                      context,
                      verse.surahNumber,
                      verse.ayah,
                    ),
              ),
              _VerseAction(
                icon: Icons.copy_rounded,
                tooltip: 'نسخ',
                onTap: () => UmmahShare.copy(context, _shareText()),
              ),
              _VerseAction(
                icon: Icons.share_rounded,
                tooltip: 'مشاركة',
                onTap: () => UmmahShare.share(_shareText()),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          QuranVerseText(
            text: verse.arabic,
            size: 24.sp * preferences.arabicScale,
            ayahNumber: verse.ayah,
          ),
          if (preferences.showTransliteration &&
              verse.transliteration.isNotEmpty) ...[
            SizedBox(height: 8.h),
            LatinText(
              verse.transliteration,
              style: TextStyles.bodySmall.copyWith(
                color: palette.purpleText,
                fontStyle: FontStyle.italic,
                height: 1.5,
              ),
            ),
          ],
          if (translation != null) ...[
            SizedBox(height: 8.h),
            LatinText(translation, rtl: preferences.translation.rtl),
          ],
        ],
      ),
    );
  }

  String _shareText() {
    final translation = verse.translationIn(preferences.translation);
    return '${TajweedMarkup.strip(verse.arabic)}\n\n'
        '${translation ?? ''}\n\n'
        '﴿سورة ${reading.surah.nameArabic} · ${ayahLabel(verse.ayah)}﴾';
  }

  Future<void> _playFromHere(BuildContext context) async {
    final catalog = context.read<QuranCatalogCubit>().state.dataOrNull;
    final listen = context.read<QuranListenCubit>();
    final reciter =
        catalog == null ? null : HubNavigation.preferredReciter(context, catalog);
    if (reciter == null) {
      showErrorSnackbar(context, 'لا يتوفر قارئ الآن، حاول لاحقاً');
      return;
    }
    final switched = listen.state.preferences.mode != ListenMode.ayahByAyah;
    await listen.playSurah(
      verse.surahNumber,
      reciter: reciter,
      fromAyah: verse.ayah,
      mode: ListenMode.ayahByAyah,
    );
    if (switched && context.mounted) {
      showInfoSnackbar(
        context,
        'بدأت التلاوة آية بآية من ${ayahLabel(verse.ayah)} '
        '(${toArabicDigits('${reading.verses.length}')} آية)',
      );
    }
  }
}

class _VerseAction extends StatelessWidget {
  const _VerseAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      color: palette.secondaryText,
      iconSize: 22.r,
      onPressed: onTap,
      icon: Icon(icon),
    );
  }
}
