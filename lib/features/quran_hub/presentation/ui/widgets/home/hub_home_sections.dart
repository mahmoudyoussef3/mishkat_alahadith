import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';

import '../../../../domain/entities/hub_catalog.dart';
import '../../../../domain/entities/hub_listening.dart';
import '../../../../domain/entities/surah_collection.dart';
import '../../../../domain/services/surah_filter.dart';
import '../../../logic/catalog/quran_hub_cubits.dart';
import '../../../logic/listen/quran_listen_cubit.dart';
import '../../helpers/hub_navigation.dart';
import '../../models/quran_hub_args.dart';
import '../hub_visuals.dart';

/// The hub's middle sections, once the catalogue has loaded.
class HubHomeSections extends StatelessWidget {
  const HubHomeSections({super.key, required this.catalog});

  final QuranCatalog catalog;

  @override
  Widget build(BuildContext context) {
    return SliverList.list(
      children: [
        _YourReciterCard(catalog: catalog),
        if (catalog.info case final info?) _LibraryStats(info: info),
        _RecitersCarousel(catalog: catalog),
        _FavoritesStrip(catalog: catalog),
        const _CollectionsCarousel(),
        const _StudyTools(),
      ],
    );
  }
}

/// Quranify's "Your reciter": the listener's reciter, with what they last
/// listened to.
class _YourReciterCard extends StatelessWidget {
  const _YourReciterCard({required this.catalog});

  final QuranCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final preferences = context.select<QuranListenCubit, ListenPreferences>(
      (cubit) => cubit.state.preferences,
    );
    final reciter =
        catalog.reciter(preferences.reciterId) ?? catalog.reciters.first;
    final last = preferences.last;
    final lastSurah = catalog.surah(last?.surahNumber);
    final lastReciter = catalog.reciter(last?.reciterId) ?? reciter;

    return UmmahSection(
      title: 'قارئك',
      actionLabel: 'تغيير',
      onAction: () => Navigator.of(context).pushNamed(Routes.quranHubReciters),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: UmmahCard(
          onTap: () => HubNavigation.openReciter(context, reciter),
          child: Row(
            children: [
              ReciterAvatar(reciter: reciter, size: 84.r, ring: true),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reciter.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.titleLarge.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      lastSurah == null
                          ? reciter.name
                          : 'آخر ما استمعت إليه: سورة ${lastSurah.nameArabic}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.primaryPurple,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed:
                          () => HubNavigation.play(
                            context,
                            catalog,
                            lastSurah?.number ?? 1,
                            reciter: lastSurah == null ? reciter : lastReciter,
                          ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        lastSurah == null ? 'ابدأ الاستماع' : 'متابعة الاستماع',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the library holds (`GET /api/quran`).
class _LibraryStats extends StatelessWidget {
  const _LibraryStats({required this.info});

  final QuranLibraryInfo info;

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('سورة', info.totalSurahs, Icons.format_list_numbered_rounded),
      ('آية', info.totalVerses, Icons.notes_rounded),
      ('جزءاً', info.totalJuzs, Icons.pie_chart_outline_rounded),
      ('صفحة', info.totalPages, Icons.auto_stories_rounded),
      ('قارئاً', info.recitersCount, Icons.mic_rounded),
    ];
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: SizedBox(
        height: 36.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: stats.length,
          separatorBuilder: (_, __) => SizedBox(width: 8.w),
          itemBuilder: (context, index) {
            final (label, value, icon) = stats[index];
            return UmmahChip(
              icon: icon,
              label: '${toArabicDigits('$value')} $label',
            );
          },
        ),
      ),
    );
  }
}

class _RecitersCarousel extends StatelessWidget {
  const _RecitersCarousel({required this.catalog});

  final QuranCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final selected = context.select<QuranListenCubit, int>(
      (cubit) => cubit.state.preferences.reciterId,
    );
    return UmmahSection(
      title: 'القرّاء',
      actionLabel: 'عرض الكل',
      onAction: () => Navigator.of(context).pushNamed(Routes.quranHubReciters),
      child: SizedBox(
        height: 128.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: catalog.reciters.length,
          separatorBuilder: (_, __) => SizedBox(width: 14.w),
          itemBuilder: (context, index) {
            final reciter = catalog.reciters[index];
            return SizedBox(
              width: 84.w,
              child: InkWell(
                borderRadius: BorderRadius.circular(16.r),
                onTap: () => HubNavigation.openReciter(context, reciter),
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ReciterAvatar(
                          reciter: reciter,
                          size: 76.r,
                          ring: reciter.id == selected,
                        ),
                        if (reciter.style == ReciterStyle.mujawwad)
                          PositionedDirectional(
                            top: -2,
                            end: -6,
                            child: UmmahChip(
                              label: 'مجوّد',
                              background: palette.goldBright,
                              foreground: palette.onGoldBright,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      reciter.displayName,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.labelMedium.copyWith(
                        color: palette.primaryText,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FavoritesStrip extends StatelessWidget {
  const _FavoritesStrip({required this.catalog});

  final QuranCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final favorites = context.select<QuranListenCubit, List<int>>(
      (cubit) => cubit.state.preferences.favoriteSurahs,
    );
    final surahs = [
      for (final number in favorites)
        if (catalog.surah(number) case final surah?) surah,
    ];
    if (surahs.isEmpty) return const SizedBox.shrink();
    return UmmahSection(
      title: 'المفضلة',
      actionLabel: 'تشغيل الكل',
      onAction:
          () => HubNavigation.play(
            context,
            catalog,
            surahs.first.number,
            queue: [for (final s in surahs) s.number],
          ),
      child: SizedBox(
        height: 96.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: surahs.length,
          separatorBuilder: (_, __) => SizedBox(width: 10.w),
          itemBuilder: (context, index) {
            final surah = surahs[index];
            return UmmahGradientTile(
              width: 150.w,
              height: 96.h,
              tint: UmmahTint.gold,
              icon: Icons.star_rounded,
              title: 'سورة ${surah.nameArabic}',
              subtitle: surahSubtitle(surah),
              onTap:
                  () => HubNavigation.play(
                    context,
                    catalog,
                    surah.number,
                    queue: [for (final s in surahs) s.number],
                  ),
            );
          },
        ),
      ),
    );
  }
}

class _CollectionsCarousel extends StatelessWidget {
  const _CollectionsCarousel();

  static const _tints = [
    UmmahTint.ocean,
    UmmahTint.night,
    UmmahTint.emerald,
    UmmahTint.gold,
    UmmahTint.dusk,
    UmmahTint.purple,
    UmmahTint.ocean,
  ];

  static const _icons = [
    Icons.wb_sunny_outlined,
    Icons.nightlight_round,
    Icons.shield_moon_outlined,
    Icons.light_mode_rounded,
    Icons.auto_stories_rounded,
    Icons.layers_rounded,
    Icons.menu_book_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    const collections = SurahCollection.all;
    return UmmahSection(
      title: 'مجموعات مختارة',
      child: SizedBox(
        height: 150.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: collections.length,
          separatorBuilder: (_, __) => SizedBox(width: 12.w),
          itemBuilder: (context, index) {
            final collection = collections[index];
            return UmmahGradientTile(
              width: 170.w,
              height: 150.h,
              tint: _tints[index % _tints.length],
              icon: _icons[index % _icons.length],
              title: collection.title,
              subtitle:
                  '${toArabicDigits('${collection.surahs.length}')} سور · ${collection.subtitle}',
              onTap:
                  () => Navigator.of(context).pushNamed(
                    Routes.quranHubCollection,
                    arguments: SurahCollectionArgs(collection.id),
                  ),
            );
          },
        ),
      ),
    );
  }
}

/// Ways to study, from UmmahAPI and from the app's own mushaf.
class _StudyTools extends StatelessWidget {
  const _StudyTools();

  @override
  Widget build(BuildContext context) {
    final tools = <(String, String, IconData, UmmahTint, VoidCallback)>[
      (
        'التفسير',
        'ابن كثير والميسّر ومعارف القرآن',
        Icons.menu_book_rounded,
        UmmahTint.emerald,
        () => _pickSurah(context, Routes.quranHubTafsir),
      ),
      (
        'المتشابهات',
        'للحفّاظ: آيات يكثر الخلط بينها',
        Icons.compare_arrows_rounded,
        UmmahTint.dusk,
        () => Navigator.of(context).pushNamed(Routes.quranHubMutashabihat),
      ),
      (
        'الأجزاء',
        'وِرد يومي جزءاً جزءاً',
        Icons.pie_chart_outline_rounded,
        UmmahTint.ocean,
        () => Navigator.of(
          context,
        ).pushNamed(Routes.quranHubJuz, arguments: const JuzArgs(1)),
      ),
      (
        'صفحات المصحف',
        'مصحف المدينة بالتجويد الملوّن',
        Icons.chrome_reader_mode_rounded,
        UmmahTint.gold,
        () => Navigator.of(
          context,
        ).pushNamed(Routes.quranHubPage, arguments: const MushafPageArgs(1)),
      ),
      (
        'المصحف الكامل',
        'القراءة دون اتصال',
        Icons.import_contacts_rounded,
        UmmahTint.night,
        () => Navigator.of(context).pushNamed(Routes.offlineMushaf),
      ),
      (
        'دليل التجويد',
        'أحكام التلاوة بالأمثلة',
        Icons.school_rounded,
        UmmahTint.emerald,
        () => Navigator.of(context).pushNamed(Routes.tajweedGuide),
      ),
    ];
    return UmmahSection(
      title: 'أدوات التدبّر والدراسة',
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: tools.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10.h,
            crossAxisSpacing: 10.w,
            mainAxisExtent: 112.h,
          ),
          itemBuilder: (context, index) {
            final (title, subtitle, icon, tint, onTap) = tools[index];
            return UmmahGradientTile(
              title: title,
              subtitle: subtitle,
              icon: icon,
              tint: tint,
              height: 112.h,
              onTap: onTap,
            );
          },
        ),
      ),
    );
  }

  /// Asks for a surah, then opens [route] at it.
  Future<void> _pickSurah(BuildContext context, String route) async {
    final catalog = context.read<QuranCatalogCubit>().state.dataOrNull;
    if (catalog == null) return;
    final navigator = Navigator.of(context);
    final surah = await showSurahPicker(context, catalog.surahs);
    if (surah != null) {
      navigator.pushNamed(route, arguments: SurahStudyArgs(surah.number));
    }
  }
}

/// A sheet listing the surahs to pick one.
Future<HubSurah?> showSurahPicker(BuildContext context, List<HubSurah> surahs) {
  final palette = AppPaletteOverride.of(context);
  return showModalBottomSheet<HubSurah>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: palette.secondaryBackground,
    builder:
        (context) => Directionality(
          textDirection: TextDirection.rtl,
          child: _SurahPicker(surahs: surahs),
        ),
  );
}

class _SurahPicker extends StatefulWidget {
  const _SurahPicker({required this.surahs});

  final List<HubSurah> surahs;

  @override
  State<_SurahPicker> createState() => _SurahPickerState();
}

class _SurahPickerState extends State<_SurahPicker> {
  final _query = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surahs = filterSurahs(widget.surahs, _filter);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder:
          (context, controller) => Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: UmmahSearchField(
                  controller: _query,
                  hint: 'ابحث باسم السورة أو رقمها',
                  onChanged: (value) => setState(() => _filter = value),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: surahs.isEmpty ? 1 : surahs.length,
                  itemBuilder: (context, index) {
                    if (surahs.isEmpty) {
                      return const ListTile(
                        title: Text('لا توجد سورة بهذا الاسم'),
                      );
                    }
                    final surah = surahs[index];
                    return UmmahListTile(
                      onTap: () => Navigator.of(context).pop(surah),
                      leading: UmmahNumberBadge(number: surah.number),
                      title: 'سورة ${surah.nameArabic}',
                      subtitle: surahSubtitle(surah),
                    );
                  },
                ),
              ),
            ],
          ),
    );
  }
}
