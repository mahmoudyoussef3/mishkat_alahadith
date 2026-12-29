import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

/// "دعاء" after a number: "٧ أدعية", "١٢٧ دعاءً".
const ArabicNoun duaNoun = ArabicNoun(
  singular: 'دعاء',
  dual: 'دعاءان',
  plural: 'أدعية',
  accusative: 'دعاءً',
);

/// "تصنيف" after a number: "٢٧ تصنيفاً".
const ArabicNoun duaCategoryNoun = ArabicNoun(
  singular: 'تصنيف',
  dual: 'تصنيفان',
  plural: 'تصنيفات',
  accusative: 'تصنيفاً',
);

/// How a dua category is shown: its Arabic title, icon and tile tint (kept
/// for callers; tiles are drawn solid, so every category shares one
/// colour).
class DuaCategoryStyle {
  final String title;
  final IconData icon;
  final UmmahTint tint;

  const DuaCategoryStyle(this.title, this.icon, this.tint);

  /// The style of [categoryId]; for an id the app does not know, the
  /// service's English [fallbackName] (or the id) with a generic icon.
  static DuaCategoryStyle of(String categoryId, {String? fallbackName}) =>
      _styles[categoryId] ??
      DuaCategoryStyle(
        fallbackName ?? categoryId,
        Icons.auto_awesome_rounded,
        UmmahTint.purple,
      );

  static const Map<String, DuaCategoryStyle> _styles = {
    'morning': DuaCategoryStyle(
      'أذكار الصباح',
      Icons.wb_sunny_rounded,
      UmmahTint.gold,
    ),
    'evening': DuaCategoryStyle(
      'أذكار المساء',
      Icons.nights_stay_rounded,
      UmmahTint.night,
    ),
    'wudu': DuaCategoryStyle(
      'الوضوء والطهارة',
      Icons.water_drop_rounded,
      UmmahTint.ocean,
    ),
    'prayer': DuaCategoryStyle(
      'أدعية الصلاة',
      Icons.front_hand_rounded,
      UmmahTint.purple,
    ),
    'after_prayer': DuaCategoryStyle(
      'أذكار بعد الصلاة',
      Icons.self_improvement_rounded,
      UmmahTint.emerald,
    ),
    'sleep': DuaCategoryStyle(
      'النوم والاستيقاظ',
      Icons.bedtime_rounded,
      UmmahTint.dusk,
    ),
    'food': DuaCategoryStyle(
      'الطعام والشراب',
      Icons.restaurant_rounded,
      UmmahTint.gold,
    ),
    'travel': DuaCategoryStyle(
      'السفر',
      Icons.flight_takeoff_rounded,
      UmmahTint.ocean,
    ),
    'home': DuaCategoryStyle('المنزل', Icons.home_rounded, UmmahTint.emerald),
    'masjid': DuaCategoryStyle(
      'المسجد',
      Icons.mosque_rounded,
      UmmahTint.purple,
    ),
    'distress': DuaCategoryStyle(
      'الكرب والهم',
      Icons.spa_rounded,
      UmmahTint.dusk,
    ),
    'forgiveness': DuaCategoryStyle(
      'الاستغفار والتوبة',
      Icons.volunteer_activism_rounded,
      UmmahTint.emerald,
    ),
    'illness': DuaCategoryStyle(
      'المرض والشفاء',
      Icons.healing_rounded,
      UmmahTint.ocean,
    ),
    'weather': DuaCategoryStyle(
      'المطر والرعد والريح',
      Icons.thunderstorm_rounded,
      UmmahTint.ocean,
    ),
    'knowledge': DuaCategoryStyle(
      'طلب العلم',
      Icons.school_rounded,
      UmmahTint.purple,
    ),
    'parents': DuaCategoryStyle(
      'الوالدان',
      Icons.family_restroom_rounded,
      UmmahTint.gold,
    ),
    'guidance': DuaCategoryStyle(
      'الهداية',
      Icons.explore_rounded,
      UmmahTint.night,
    ),
    'gratitude': DuaCategoryStyle(
      'الشكر والحمد',
      Icons.favorite_rounded,
      UmmahTint.gold,
    ),
    'protection': DuaCategoryStyle(
      'التحصين والحفظ',
      Icons.shield_rounded,
      UmmahTint.night,
    ),
    'dhikr': DuaCategoryStyle(
      'الذكر',
      Icons.all_inclusive_rounded,
      UmmahTint.emerald,
    ),
    'marriage': DuaCategoryStyle(
      'الزواج والأسرة',
      Icons.people_alt_rounded,
      UmmahTint.dusk,
    ),
    'hajj': DuaCategoryStyle(
      'الحج والعمرة',
      Icons.hiking_rounded,
      UmmahTint.purple,
    ),
    'grief': DuaCategoryStyle(
      'الحزن والمصيبة',
      Icons.local_florist_rounded,
      UmmahTint.night,
    ),
    'children': DuaCategoryStyle(
      'الأبناء والمولود',
      Icons.child_care_rounded,
      UmmahTint.gold,
    ),
    'business': DuaCategoryStyle(
      'الرزق والتجارة',
      Icons.storefront_rounded,
      UmmahTint.emerald,
    ),
    'night_prayer': DuaCategoryStyle(
      'قيام الليل',
      Icons.dark_mode_rounded,
      UmmahTint.night,
    ),
    'quran_recitation': DuaCategoryStyle(
      'تلاوة القرآن',
      Icons.menu_book_rounded,
      UmmahTint.purple,
    ),
  };
}
