import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/images/app_image_cache.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/reciter_portrait.dart';
import '../../../domain/services/tajweed_markup.dart';
import '../../logic/reciter_photos/reciter_photos_cubit.dart';

/// The tint a reciter's avatar is drawn in: fixed per reciter, so each is
/// recognisable from screen to screen.
UmmahTint tintOfReciter(int id) =>
    UmmahTint.values[id % UmmahTint.values.length];

/// A reciter's round avatar: their portrait when one is known, kept on the
/// device after the first download; otherwise (and while it loads, or when
/// it cannot) a gradient disc with the first letter of their name.
class ReciterAvatar extends StatelessWidget {
  const ReciterAvatar({
    super.key,
    required this.reciter,
    this.size,
    this.ring = false,
  });

  final HubReciter reciter;
  final double? size;

  /// A gold ring, for the selected reciter.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final side = size ?? 64.r;
    final inset = ring ? 3.0 : 0.0;
    final letters = _LetterDisc(reciter: reciter, side: side);
    return Container(
      width: side,
      height: side,
      padding: EdgeInsets.all(inset),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: ring ? Border.all(color: palette.goldBright, width: 2.5) : null,
      ),
      child: BlocSelector<ReciterPhotosCubit, ReciterPhotos, ReciterPortrait?>(
        selector: (photos) => photos.portraitOf(reciter.id),
        builder: (context, portrait) {
          if (portrait == null) return letters;
          final photoSide = side - inset * 2;
          return ClipOval(
            child: CachedNetworkImage(
              imageUrl: portrait.imageUrl,
              httpHeaders: const {
                'User-Agent':
                    'MishkatAlAhadith/1.0 (https://github.com/mahmoudyoussef3/mishkat_alahadith)',
              },
              cacheManager: AppImageCache.instance,
              width: photoSide,
              height: photoSide,
              fit: BoxFit.cover,
              // Portraits are framed head-and-shoulders: keep the face.
              alignment: Alignment.topCenter,
              // Decoded at the size it is shown, not the file's.
              memCacheWidth:
                  (photoSide * MediaQuery.devicePixelRatioOf(context)).round(),
              fadeInDuration: const Duration(milliseconds: 200),
              fadeOutDuration: Duration.zero,
              placeholder: (_, _) => letters,
              errorWidget: (_, _, _) => letters,
            ),
          );
        },
      ),
    );
  }
}

/// The lettered gradient disc a reciter without a photo is drawn as.
class _LetterDisc extends StatelessWidget {
  const _LetterDisc({required this.reciter, required this.side});

  final HubReciter reciter;
  final double side;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final (start, end) = tintOfReciter(reciter.id).colors(palette);
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [start, end],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.graphic_eq_rounded,
            size: side * 0.9,
            color: Colors.white.withValues(alpha: 0.06),
          ),
          Text(
            _initial(reciter),
            style: TextStyles.arabicTitle.copyWith(
              fontSize: side * 0.38,
              color: Colors.white,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  /// The first letter of the name proper, past «عبد» and «أبو» prefixes
  /// that would make half the avatars alike.
  static String _initial(HubReciter reciter) {
    final words = reciter.displayName.split(RegExp(r'\s+'));
    final name = words.firstOrNull ?? '';
    if (name.isEmpty) return '؟';
    return name.characters.first;
  }
}

/// «مكية · ٧ آيات».
String surahSubtitle(HubSurah surah) {
  final place = switch (surah.revelationPlace) {
    RevelationPlace.makkah => 'مكية',
    RevelationPlace.madinah => 'مدنية',
  };
  return '$place · ${toArabicDigits('${surah.versesCount}')} آية';
}

/// «الآية ٢٥٥».
String ayahLabel(int ayah) => 'الآية ${toArabicDigits('$ayah')}';

/// Arabic Quran text; in the tajweed script, each rule coloured.
class QuranVerseText extends StatelessWidget {
  const QuranVerseText({
    super.key,
    required this.text,
    this.size,
    this.color,
    this.textAlign = TextAlign.justify,
    this.ayahNumber,
    this.plain = false,
  });

  /// Shows the text as the backend sends it: no tajweed colouring.
  final bool plain;

  /// The verse, with or without tajweed markup.
  final String text;
  final double? size;
  final Color? color;
  final TextAlign textAlign;

  /// Appended as an ornamented number, when given.
  final int? ayahNumber;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ink = color ?? palette.primaryText;
    final base = QuranTextStyles.mushafText(color: ink, size: size ?? 24.sp);
    final runs =
        plain
            ? [TajweedRun(TajweedMarkup.strip(text))]
            : TajweedMarkup.parseVerse(text);
    final number = ayahNumber;
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          for (final run in runs)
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
          if (number != null)
            TextSpan(
              text: ' ﴿${toArabicDigits('$number')}﴾',
              style: TextStyle(color: palette.primaryGold),
            ),
        ],
      ),
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
    );
  }
}

/// The colour of [family] on [palette]'s paper, [ink] for plain text.
Color tajweedColor(TajweedFamily family, AppPalette palette, Color ink) {
  final dark = palette.isDark;
  return switch (family) {
    TajweedFamily.none || TajweedFamily.ayahEnd => ink,
    TajweedFamily.silent => palette.gray,
    TajweedFamily.madd =>
      dark ? const Color(0xFFFF8A80) : const Color(0xFFC62828),
    TajweedFamily.ghunnah =>
      dark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
    TajweedFamily.ikhfa =>
      dark ? const Color(0xFFCE93D8) : const Color(0xFF8E24AA),
    TajweedFamily.idgham =>
      dark ? const Color(0xFF90CAF9) : const Color(0xFF1565C0),
    TajweedFamily.iqlab =>
      dark ? const Color(0xFF80DEEA) : const Color(0xFF00838F),
    TajweedFamily.qalqalah =>
      dark ? const Color(0xFFFFCC80) : const Color(0xFFEF6C00),
    TajweedFamily.other => palette.primaryGold,
  };
}

/// The legend of the colours [QuranVerseText] uses.
class TajweedLegend extends StatelessWidget {
  const TajweedLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Wrap(
      spacing: 8.w,
      runSpacing: 6.h,
      children: [
        for (final family in TajweedFamily.values)
          if (family.label.isNotEmpty && family != TajweedFamily.other)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10.r,
                  height: 10.r,
                  decoration: BoxDecoration(
                    color: tajweedColor(family, palette, palette.primaryText),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  family.label,
                  style: TextStyles.labelSmall.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
      ],
    );
  }
}
