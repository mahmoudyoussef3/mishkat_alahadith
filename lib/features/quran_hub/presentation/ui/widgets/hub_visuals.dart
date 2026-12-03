import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/images/app_image_cache.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/quran_styles.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/reciter_portrait.dart';
import '../../../domain/services/tajweed_markup.dart';
import '../../logic/reciter_photos/reciter_photos_cubit.dart';

/// A reciter's round avatar: their portrait when one is known, kept on the
/// device after the first download; otherwise (and while it loads, or when
/// it cannot) an accent disc with the first letter of their name.
class ReciterAvatar extends StatelessWidget {
  const ReciterAvatar({
    super.key,
    required this.reciter,
    this.size,
    this.ring = false,
  });

  final HubReciter reciter;
  final double? size;

  /// An accent ring, for the selected reciter.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final side = size ?? 64.r;
    final inset = ring ? 3.0 : 0.0;
    final photoSide = side - inset * 2;
    final letters = _LetterDisc(reciter: reciter, side: photoSide);
    return Container(
      width: side,
      height: side,
      padding: EdgeInsets.all(inset),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: ring ? Border.all(color: palette.goldBright, width: 2.5) : null,
      ),
      child: ClipOval(
        child: ReciterPhoto(
          reciter: reciter,
          width: photoSide,
          height: photoSide,
          fallback: letters,
        ),
      ),
    );
  }
}

/// [reciter]'s portrait filling [width] × [height], or [fallback] while it
/// loads, when it cannot, and for a reciter without one.
///
/// The portrait is looked up on every build rather than once: the same
/// widget is handed another reciter when the listener picks one, and must
/// then show theirs, not keep the last one's.
class ReciterPhoto extends StatelessWidget {
  const ReciterPhoto({
    super.key,
    required this.reciter,
    required this.width,
    required this.height,
    required this.fallback,
  });

  final HubReciter reciter;
  final double width;
  final double height;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final portrait = context.select<ReciterPhotosCubit, ReciterPortrait?>(
      (cubit) => cubit.state.portraitOf(reciter.id),
    );
    if (portrait == null) return fallback;
    return CachedNetworkImage(
      // A new reciter is a new image: nothing of the last one is kept.
      key: ValueKey(portrait.imageUrl),
      imageUrl: portrait.imageUrl,
      httpHeaders: const {
        'User-Agent':
            'MishkatAlAhadith/1.0 (https://github.com/mahmoudyoussef3/mishkat_alahadith)',
      },
      cacheManager: AppImageCache.instance,
      width: width,
      height: height,
      fit: BoxFit.cover,
      // Portraits are framed head-and-shoulders: keep the face.
      alignment: Alignment.topCenter,
      // Decoded at the size it is shown, not the file's.
      memCacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: Duration.zero,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}

/// A reciter as a large round portrait with their name beneath, and a
/// small pill over the top of the circle: «قارئك» for the listener's
/// reciter, «مجوّد» for a mujawwad recitation.
class ReciterCircleCard extends StatelessWidget {
  const ReciterCircleCard({
    super.key,
    required this.reciter,
    required this.onTap,
    this.selected = false,
    this.size,
  });

  final HubReciter reciter;
  final VoidCallback onTap;
  final bool selected;

  /// The portrait's diameter; 92 by default.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final side = size ?? 92.r;
    final badgeHeight = 22.r;
    final (badge, badgeFill, badgeInk) = switch ((selected, reciter.style)) {
      (true, _) => ('قارئك', palette.primaryPurple, ColorsManager.white),
      (false, ReciterStyle.mujawwad) => (
        'مجوّد',
        palette.goldSoft,
        palette.goldInk,
      ),
      (false, ReciterStyle.murattal) => (null, null, null),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: [reciter.displayName, if (badge != null) badge].join('، '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: Column(
          children: [
            SizedBox(
              height: side + badgeHeight / 2,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: badgeHeight / 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.card(palette),
                      ),
                      child: ReciterAvatar(
                        reciter: reciter,
                        size: side,
                        ring: selected,
                      ),
                    ),
                  ),
                  if (badge != null)
                    Container(
                      height: badgeHeight,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: badgeFill,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: palette.cardBackground,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        badge,
                        style: TextStyles.caption.copyWith(
                          color: badgeInk,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              reciter.displayName,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.labelLarge.copyWith(
                color: palette.primaryText,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The lettered disc a reciter without a photo is drawn as.
class _LetterDisc extends StatelessWidget {
  const _LetterDisc({required this.reciter, required this.side});

  final HubReciter reciter;
  final double side;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.goldSoft,
        border: Border.all(color: palette.border),
      ),
      child: Text(
        reciterInitial(reciter),
        style: TextStyles.arabicTitle.copyWith(
          fontSize: side * 0.38,
          color: palette.goldInk,
          height: 1.1,
        ),
      ),
    );
  }
}

/// The letter a reciter without a portrait is drawn as: the first of their
/// name.
String reciterInitial(HubReciter reciter) {
  final words = reciter.displayName.split(RegExp(r'\s+'));
  final name = words.firstOrNull ?? '';
  if (name.isEmpty) return '؟';
  return name.characters.first;
}

/// A surah or ayah number in a gold pill, the leading mark of a Quran row;
/// shows [icon] on the action fill instead while [active] (being recited).
///
/// [size] is the pill's height (36 by default); long numbers widen it.
class HubNumberBadge extends StatelessWidget {
  const HubNumberBadge({
    super.key,
    required this.number,
    this.active = false,
    this.icon = Icons.graphic_eq_rounded,
    this.size,
  });

  final int number;
  final bool active;
  final IconData icon;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final side = size ?? AppSizes.chip.r;
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.curve,
      constraints: BoxConstraints(minWidth: side, minHeight: side),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s1.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? palette.primaryPurple : palette.goldSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child:
          active
              ? Icon(icon, size: side * 0.48, color: ColorsManager.white)
              : Text(
                toArabicDigits('$number'),
                style: TextStyles.chipLabel.copyWith(
                  color: palette.goldInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
    );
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
