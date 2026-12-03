import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../../domain/entities/hub_listening.dart';
import '../../../../domain/entities/surah_collection.dart';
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
        _RecitersCarousel(catalog: catalog),
        _FavoritesStrip(catalog: catalog),
        const _CollectionsGrid(),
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
        catalog.reciter(preferences.reciterId) ?? catalog.reciters.firstOrNull;
    if (reciter == null) return const SizedBox.shrink();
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
              SizedBox(width: 16.w),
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
                        fontWeight: FontWeight.w700,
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
                    SizedBox(height: 12.h),
                    FilledButton.icon(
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

/// The reciters as round portraits, the listener's marked.
class _RecitersCarousel extends StatelessWidget {
  const _RecitersCarousel({required this.catalog});

  final QuranCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final selected = context.select<QuranListenCubit, int>(
      (cubit) => cubit.state.preferences.reciterId,
    );
    if (catalog.reciters.isEmpty) return const SizedBox.shrink();

    final avatarSize = 92.r;
    final nameLine =
        MediaQuery.textScalerOf(
          context,
        ).scale(TextStyles.labelLarge.fontSize!) *
        1.3;

    return UmmahSection(
      title: 'القرّاء',
      actionLabel: 'عرض الكل',
      onAction: () => Navigator.of(context).pushNamed(Routes.quranHubReciters),
      child: SizedBox(
        // The portrait, half its badge, and two lines of name.
        height: avatarSize + 11.r + 8.h + nameLine * 2 + 8.h,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: catalog.reciters.length,
          separatorBuilder: (_, __) => SizedBox(width: 12.w),
          itemBuilder: (context, index) {
            final reciter = catalog.reciters[index];
            return SizedBox(
              width: avatarSize + 12.w,
              child: ReciterCircleCard(
                reciter: reciter,
                size: avatarSize,
                selected: reciter.id == selected,
                onTap: () => HubNavigation.openReciter(context, reciter),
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
          separatorBuilder: (_, __) => SizedBox(width: 8.w),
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

/// The curated collections as a two-column grid of tinted tiles.
class _CollectionsGrid extends StatelessWidget {
  const _CollectionsGrid();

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
    final scaler = MediaQuery.textScalerOf(context);
    // Icon row, title, two lines of subtitle and the padding around them.
    final extent =
        32.r +
        24.h +
        scaler.scale(TextStyles.titleSmall.fontSize!) * 1.5 +
        scaler.scale(TextStyles.caption.fontSize!) * 1.5 * 2 +
        36.h;
    return UmmahSection(
      title: 'مجموعات مختارة',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: collections.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          mainAxisExtent: extent,
        ),
        itemBuilder: (context, index) {
          final collection = collections[index];
          return _CollectionTile(
            collection: collection,
            icon: _icons[index % _icons.length],
            // Alternates the brand's two soft tints across the grid.
            accent: index.isEven,
          );
        },
      ),
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({
    required this.collection,
    required this.icon,
    required this.accent,
  });

  final SurahCollection collection;
  final IconData icon;

  /// Drawn in the Quran accent's tint rather than the primary's.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final ground = accent ? palette.goldSoft : palette.primarySoft;
    final ink = accent ? palette.goldInk : palette.purpleText;
    final radius = BorderRadius.circular(AppRadius.lg.r);
    return Semantics(
      button: true,
      label:
          '${collection.title}، ${collection.subtitle}، '
          '${arabicCount(collection.surahs.length, ArabicNoun.surah)}',
      excludeSemantics: true,
      child: Material(
        color: ground,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap:
              () => Navigator.of(context).pushNamed(
                Routes.quranHubCollection,
                arguments: SurahCollectionArgs(collection.id),
              ),
          child: Stack(
            children: [
              // The collection's icon, large and faint, as a watermark.
              PositionedDirectional(
                end: -14.r,
                bottom: -14.r,
                child: Icon(
                  icon,
                  size: 88.r,
                  color: ink.withValues(alpha: 0.08),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(12.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32.r,
                          height: 32.r,
                          decoration: BoxDecoration(
                            color: palette.cardBackground,
                            borderRadius: BorderRadius.circular(AppRadius.sm.r),
                          ),
                          child: Icon(icon, color: ink, size: 18.r),
                        ),
                        const Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: palette.cardBackground,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            arabicCount(
                              collection.surahs.length,
                              ArabicNoun.surah,
                            ),
                            style: TextStyles.caption.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      collection.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.titleSmall.copyWith(
                        color: palette.primaryText,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                    Text(
                      collection.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                        height: 1.5,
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
