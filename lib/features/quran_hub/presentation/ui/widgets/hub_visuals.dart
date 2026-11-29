import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/services/tajweed_markup.dart';

/// The tint a reciter's avatar is drawn in: fixed per reciter, so each is
/// recognisable from screen to screen.
UmmahTint tintOfReciter(int id) =>
    UmmahTint.values[id % UmmahTint.values.length];

/// A reciter's round avatar: a gradient disc with the first letter of their
/// name, as UmmahAPI carries no photos.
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
    final (start, end) = tintOfReciter(reciter.id).colors(palette);
    final letter = _initial(reciter);
    return Container(
      width: side,
      height: side,
      padding: EdgeInsets.all(ring ? 3 : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: ring ? Border.all(color: palette.goldBright, width: 2.5) : null,
      ),
      child: DecoratedBox(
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
              letter,
              style: TextStyles.arabicTitle.copyWith(
                fontSize: side * 0.38,
                color: Colors.white,
                height: 1.1,
              ),
            ),
          ],
        ),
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
  });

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
    final runs = TajweedMarkup.parseVerse(text);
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

/// Latin text — a translation or transliteration — set left to right.
class LatinText extends StatelessWidget {
  const LatinText(
    this.text, {
    super.key,
    this.style,
    this.rtl = false,
    this.maxLines,
  });

  final String text;
  final TextStyle? style;

  /// For the translations written right to left (Urdu).
  final bool rtl;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Text(
      text,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      textAlign: rtl ? TextAlign.right : TextAlign.left,
      style:
          style ??
          TextStyles.bodyMedium.copyWith(
            color: palette.secondaryText,
            height: 1.6,
          ),
    );
  }
}
