import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/notification/notification_toggle/notification_toggle_cubit.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../../domain/entities/hub_listening.dart';
import '../../../../domain/entities/surah_collection.dart';
import '../../../logic/catalog/quran_hub_cubits.dart';
import '../../../logic/listen/quran_listen_cubit.dart';
import '../../../logic/reminders/collection_reminders_cubit.dart';
import '../../helpers/hub_navigation.dart';
import '../../models/quran_hub_args.dart';
import '../hub_visuals.dart';

/// The hub's listening sections, once the catalogue has loaded.
class HubListeningSections extends StatelessWidget {
  const HubListeningSections({super.key, required this.catalog});

  final QuranCatalog catalog;

  @override
  Widget build(BuildContext context) {
    return SliverList.list(
      children: [
        _YourReciterCard(catalog: catalog),
        _FavoritesStrip(catalog: catalog),
        _RecitersCarousel(catalog: catalog),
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

/// The curated collections, two to a row; an odd last one spans the row.
///
/// Offers to remind the listener of the collections tied to a time while
/// those reminders are off; they are turned off again in the notification
/// settings. Expects a [CollectionRemindersCubit].
class HubCollectionsGrid extends StatelessWidget {
  const HubCollectionsGrid({super.key, this.collections = SurahCollection.all});

  final List<SurahCollection> collections;

  @override
  Widget build(BuildContext context) {
    if (collections.isEmpty) return const SizedBox.shrink();
    final gap = AppSpacing.s3;
    final grid = Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
      child: Column(
        children: [
          for (var i = 0; i < collections.length; i += 2)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : gap.h),
              child:
                  i + 1 < collections.length
                      // Both tiles of a row take the taller one's height.
                      ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _CollectionTile(
                                collection: collections[i],
                              ),
                            ),
                            SizedBox(width: gap.w),
                            Expanded(
                              child: _CollectionTile(
                                collection: collections[i + 1],
                              ),
                            ),
                          ],
                        ),
                      )
                      : _CollectionTile(collection: collections[i], wide: true),
            ),
        ],
      ),
    );
    return BlocListener<CollectionRemindersCubit, NotificationToggleState>(
      listenWhen:
          (previous, current) =>
              current.notice != null &&
              !identical(previous.notice, current.notice),
      listener: (context, state) {
        final notice = state.notice!;
        if (notice.isError) {
          showErrorSnackbar(context, notice.message);
        } else {
          showInfoSnackbar(context, notice.message);
        }
      },
      // Only the header changes with the switch; the grid is built once.
      child:
          BlocSelector<CollectionRemindersCubit, NotificationToggleState, bool>(
            selector: (state) => state.enabled,
            builder:
                (context, remindersOn) => UmmahSection(
                  title: 'مجموعات مختارة',
                  actionLabel: remindersOn ? null : 'ذكّرني',
                  onAction:
                      remindersOn
                          ? null
                          : () => context
                              .read<CollectionRemindersCubit>()
                              .toggle(true),
                  child: grid,
                ),
          ),
    );
  }
}

/// The mark of a curated collection, by its id.
IconData _collectionIcon(String id) => switch (id) {
  'friday' => Icons.mosque_rounded,
  'sleep' => Icons.bedtime_rounded,
  'protection' => Icons.shield_moon_rounded,
  'morning' => Icons.wb_twilight_rounded,
  'stories' => Icons.auto_stories_rounded,
  'long_seven' => Icons.layers_rounded,
  'juz_amma' => Icons.menu_book_rounded,
  _ => Icons.queue_music_rounded,
};

/// A collection on a card: its mark in a Quran-accent well, the surah
/// count, the title and the surahs it opens with.
///
/// Half width it stacks the mark over the text; [wide] lays them in a row.
class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.collection, this.wide = false});

  final SurahCollection collection;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final count = arabicCount(collection.surahs.length, ArabicNoun.surah);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg.r),
      side: BorderSide(color: palette.border),
    );

    final well = Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        color: palette.goldSoft,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child: Icon(
        _collectionIcon(collection.id),
        size: AppSizes.icon.r,
        color: palette.goldInk,
      ),
    );
    final countLabel = Text(
      count,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyles.caption.copyWith(
        color: palette.gray,
        fontWeight: FontWeight.w600,
      ),
    );
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          collection.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.titleMedium.copyWith(
            color: palette.primaryText,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          collection.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyles.caption.copyWith(color: palette.secondaryText),
        ),
      ],
    );

    return Semantics(
      button: true,
      label: '${collection.title}، ${collection.subtitle}، $count',
      excludeSemantics: true,
      child: Material(
        color: palette.cardBackground,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: shape,
          onTap:
              () => Navigator.of(context).pushNamed(
                Routes.quranHubCollection,
                arguments: SurahCollectionArgs(collection.id),
              ),
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.s3.r),
            child:
                wide
                    ? Row(
                      children: [
                        well,
                        SizedBox(width: AppSpacing.s3.w),
                        Expanded(child: text),
                        SizedBox(width: AppSpacing.s2.w),
                        countLabel,
                      ],
                    )
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            well,
                            const Spacer(),
                            Flexible(child: countLabel),
                          ],
                        ),
                        SizedBox(height: AppSpacing.s3.h),
                        text,
                      ],
                    ),
          ),
        ),
      ),
    );
  }
}
