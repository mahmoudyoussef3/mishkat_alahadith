import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../../domain/entities/hub_catalog.dart';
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
        const _CollectionsList(),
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

class _RecitersCarousel extends StatelessWidget {
  const _RecitersCarousel({required this.catalog});

  final QuranCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final selected = context.select<QuranListenCubit, int>(
      (cubit) => cubit.state.preferences.reciterId,
    );
    if (catalog.reciters.isEmpty) return const SizedBox.shrink();

    final avatarSize = 60.r;
    final nameStyle = TextStyles.labelMedium.copyWith(
      color: palette.primaryText,
      fontWeight: FontWeight.w700,
      height: 1.3,
    );
    final recitationStyle = TextStyles.caption.copyWith(
      color: palette.secondaryText,
      height: 1.3,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final nameHeight = scaler.scale(nameStyle.fontSize!) * 1.3 * 2;
    final recitationHeight = scaler.scale(recitationStyle.fontSize!) * 1.3;

    return UmmahSection(
      title: 'القرّاء',
      actionLabel: 'عرض الكل',
      onAction: () => Navigator.of(context).pushNamed(Routes.quranHubReciters),
      child: SizedBox(
        height: avatarSize + nameHeight + recitationHeight + 40.r,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          itemCount: catalog.reciters.length,
          separatorBuilder: (_, __) => SizedBox(width: 10.w),
          itemBuilder: (context, index) {
            final reciter = catalog.reciters[index];
            final isSelected = reciter.id == selected;
            final recitation = switch (reciter.style) {
              ReciterStyle.mujawwad => 'مجوّد',
              ReciterStyle.murattal => 'مرتّل',
            };
            return SizedBox(
              width: 110.w,
              child: Semantics(
                button: true,
                selected: isSelected,
                child: UmmahCard(
                  padding: EdgeInsets.all(10.r),
                  onTap: () => HubNavigation.openReciter(context, reciter),
                  child: Column(
                    children: [
                      ExcludeSemantics(
                        child: ReciterAvatar(
                          reciter: reciter,
                          size: avatarSize,
                          ring: isSelected,
                        ),
                      ),
                      SizedBox(height: 8.r),
                      Expanded(
                        child: Center(
                          child: Text(
                            reciter.displayName,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: nameStyle,
                          ),
                        ),
                      ),
                      SizedBox(height: 4.r),
                      Text(
                        recitation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: recitationStyle,
                      ),
                    ],
                  ),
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

class _CollectionsList extends StatelessWidget {
  const _CollectionsList();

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
    final palette = AppPaletteOverride.of(context);
    const collections = SurahCollection.all;
    return UmmahSection(
      title: 'مجموعات مختارة',
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            for (final (index, collection) in collections.indexed)
              UmmahListTile(
                title: collection.title,
                subtitle: collection.subtitle,
                leading: Container(
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    _icons[index % _icons.length],
                    color: palette.purpleText,
                    size: 20.r,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: palette.secondaryText,
                  size: 20.r,
                ),
                onTap:
                    () => Navigator.of(context).pushNamed(
                      Routes.quranHubCollection,
                      arguments: SurahCollectionArgs(collection.id),
                    ),
              ),
          ],
        ),
      ),
    );
  }
}
