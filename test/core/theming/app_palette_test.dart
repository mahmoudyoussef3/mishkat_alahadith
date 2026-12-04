import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final palette in [AppPalette.light, AppPalette.dark]) {
    final name = palette.isDark ? 'dark' : 'light';

    group('$name palette', () {
      test('primary text meets WCAG AAA on every reading surface', () {
        for (final surface in [
          palette.secondaryBackground,
          palette.cardBackground,
          palette.elevatedSurface,
        ]) {
          expect(_contrast(palette.primaryText, surface), greaterThan(7));
        }
      });

      test('primary text avoids glare from maximum contrast', () {
        expect(
          _contrast(palette.primaryText, palette.secondaryBackground),
          lessThan(16),
        );
      });

      test('secondary text meets WCAG AA on cards', () {
        expect(
          _contrast(palette.secondaryText, palette.cardBackground),
          greaterThan(4.5),
        );
      });

      test('accent and status colors stay visible on cards', () {
        for (final accent in [
          palette.primaryPurple,
          palette.purpleText,
          palette.primaryGold,
          palette.success,
          palette.warning,
          palette.error,
          palette.info,
          palette.hadithGood,
        ]) {
          expect(_contrast(accent, palette.cardBackground), greaterThan(3));
        }
      });

      test('brand text stays readable on brand-tinted fills', () {
        expect(
          _contrast(palette.purpleText, palette.primarySoft),
          greaterThan(4.5),
        );
      });

      test('grade labels meet WCAG AA on their tinted badges', () {
        for (final (text, fill) in [
          (palette.success, palette.successSoft),
          (palette.hadithGood, palette.goldSoft),
          (palette.error, palette.errorSoft),
        ]) {
          expect(_contrast(text, fill), greaterThan(4.5));
        }
      });

      test('the sand control colour stays visible on cards', () {
        expect(
          _contrast(palette.sandInk, palette.cardBackground),
          greaterThan(3),
        );
      });

      test('text on sand surfaces meets WCAG AA', () {
        expect(
          _contrast(palette.primaryText, palette.sandSoft),
          greaterThan(4.5),
        );
      });

      test('the sand frame stands out from the reading surface', () {
        expect(
          _contrast(palette.sand, palette.secondaryBackground),
          greaterThan(1.5),
        );
        expect(_contrast(palette.sand, palette.sandSoft), greaterThan(1.5));
      });

      test('text on gold surfaces meets WCAG AA', () {
        expect(_contrast(palette.goldInk, palette.goldSoft), greaterThan(4.5));
        expect(
          _contrast(palette.onGoldBright, palette.goldBright),
          greaterThan(4.5),
        );
      });

      test('white text meets WCAG AAA on the hero surface', () {
        expect(_contrast(Colors.white, palette.heroBackground), greaterThan(7));
      });

      test('the selected filter pill keeps its label readable', () {
        // Selected pills invert: page background text on a primary text fill.
        expect(
          _contrast(palette.secondaryBackground, palette.primaryText),
          greaterThan(7),
        );
      });

      test('white button text meets WCAG AA on the action fill', () {
        expect(
          _contrast(Colors.white, palette.primaryPurple),
          greaterThan(4.5),
        );
      });

      test('muted header text meets WCAG AA on the header', () {
        expect(
          _contrast(palette.onHeaderMuted, palette.heroBackground),
          greaterThan(4.5),
        );
      });

      test('the lamp gold stays readable on the header', () {
        expect(
          _contrast(palette.goldBright, palette.heroBackground),
          greaterThan(4.5),
        );
      });

      test('white header text meets WCAG AA across the header gradient', () {
        for (final stop in [palette.headerStart, palette.headerEnd]) {
          expect(_contrast(Colors.white, stop), greaterThan(4.5));
        }
      });

      test('grade accents meet WCAG AA as small text on cards', () {
        for (final accent in [palette.gradeSahih, palette.gradeHasan]) {
          expect(_contrast(accent, palette.cardBackground), greaterThan(4.5));
        }
      });

      test('grade badges meet WCAG AA on their tinted fills', () {
        for (final grade in HadithGrade.values) {
          expect(
            _contrast(palette.gradeAccent(grade), palette.gradeSoft(grade)),
            greaterThan(4.5),
          );
        }
      });

      test('hadith of the day text stays readable on its parchment wash', () {
        expect(
          _contrast(palette.primaryText, palette.featuredWash),
          greaterThan(7),
        );
        expect(
          _contrast(palette.secondaryText, palette.featuredWash),
          greaterThan(4.5),
        );
      });

      test('the ornament glyph stays visible on the parchment wash', () {
        expect(
          _contrast(palette.ornamentInk, palette.featuredWash),
          greaterThan(3),
        );
      });
    });
  }
}
