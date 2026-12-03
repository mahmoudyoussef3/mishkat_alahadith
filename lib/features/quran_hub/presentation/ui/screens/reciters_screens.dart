import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_text_fold.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:url_launcher/link.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/reciter_portrait.dart';
import '../../../domain/entities/surah_collection.dart';
import '../../../domain/services/surah_filter.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/common/hub_load.dart';
import '../../logic/listen/quran_listen_cubit.dart';
import '../../logic/reciter_photos/reciter_photos_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/hub_surah_tile.dart';
import '../widgets/hub_visuals.dart';

/// Every reciter, the listener's marked.
class RecitersScreen extends StatefulWidget {
  const RecitersScreen({super.key});

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<HubReciter> _filter(List<HubReciter> reciters) {
    if (_query.isEmpty) return reciters;
    return [
      for (final reciter in reciters)
        if (ArabicTextFold.foldSpelling(reciter.nameArabic).contains(_query) ||
            reciter.name.toLowerCase().contains(_query))
          reciter,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return UmmahScreen(
      title: 'القرّاء',
      subtitle: 'اختر صوتاً تحبه لتستمع إليه',
      onRefresh: context.read<QuranCatalogCubit>().load,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: UmmahSearchField(
              controller: _search,
              hint: 'ابحث عن قارئ',
              onChanged:
                  (value) => setState(() {
                    _query = ArabicTextFold.foldSpelling(
                      value.trim().toLowerCase(),
                    );
                  }),
            ),
          ),
        ),
        BlocBuilder<QuranCatalogCubit, HubLoad<QuranCatalog>>(
          builder:
              (context, state) => switch (state) {
                HubLoaded(:final data) => switch (_filter(data.reciters)) {
                  [] => const UmmahEmptySliver(
                    title: 'لا يوجد قارئ بهذا الاسم',
                  ),
                  final reciters => SliverPadding(
                    padding: EdgeInsets.all(16.r),
                    sliver: SliverGrid.builder(
                      itemCount: reciters.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 16.h,
                        crossAxisSpacing: 12.w,
                        mainAxisExtent: 150.h,
                      ),
                      itemBuilder: (context, index) {
                        final reciter = reciters[index];
                        return BlocSelector<
                          QuranListenCubit,
                          QuranListenState,
                          bool
                        >(
                          selector:
                              (state) =>
                                  state.preferences.reciterId == reciter.id,
                          builder:
                              (context, selected) => InkWell(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md.r,
                                ),
                                onTap:
                                    () => HubNavigation.openReciter(
                                      context,
                                      reciter,
                                    ),
                                child: Column(
                                  children: [
                                    ReciterAvatar(
                                      reciter: reciter,
                                      size: 88.r,
                                      ring: selected,
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      reciter.displayName,
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyles.labelLarge.copyWith(
                                        color: palette.primaryText,
                                        height: 1.3,
                                      ),
                                    ),
                                    if (reciter.style == ReciterStyle.mujawwad)
                                      Text(
                                        'مجوّد',
                                        style: TextStyles.caption.copyWith(
                                          color: palette.primaryGold,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                        );
                      },
                    ),
                  ),
                },
                HubLoadFailed(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: context.read<QuranCatalogCubit>().load,
                ),
                HubLoading() => const UmmahLoadingSliver(),
              },
        ),
      ],
    );
  }
}

/// A reciter's page: their portrait on the header surface, shuffle and
/// play, and every surah in their voice.
class ReciterScreen extends StatelessWidget {
  const ReciterScreen({super.key, required this.reciterId});

  final int reciterId;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: palette.secondaryBackground,
        body: BlocBuilder<QuranCatalogCubit, HubLoad<QuranCatalog>>(
          builder:
              (context, state) => switch (state) {
                HubLoaded(:final data) => switch (data.reciter(reciterId)) {
                  final reciter? => _ReciterBody(
                    catalog: data,
                    reciter: reciter,
                  ),
                  null => const CustomScrollView(
                    slivers: [UmmahEmptySliver(title: 'هذا القارئ غير متاح')],
                  ),
                },
                HubLoadFailed(:final message) => CustomScrollView(
                  slivers: [
                    UmmahErrorSliver(
                      message: message,
                      onRetry: context.read<QuranCatalogCubit>().load,
                    ),
                  ],
                ),
                HubLoading() => const SafeArea(
                  child: CustomScrollView(slivers: [UmmahLoadingSliver()]),
                ),
              },
        ),
      ),
    );
  }
}

class _ReciterBody extends StatefulWidget {
  const _ReciterBody({required this.catalog, required this.reciter});

  final QuranCatalog catalog;
  final HubReciter reciter;

  @override
  State<_ReciterBody> createState() => _ReciterBodyState();
}

class _ReciterBodyState extends State<_ReciterBody> {
  final _query = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<HubSurah> get _surahs => filterSurahs(widget.catalog.surahs, _filter);

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final reciter = widget.reciter;
    final surahs = _surahs;
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(child: _ReciterHeader(reciter: reciter)),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        () => HubNavigation.play(
                          context,
                          widget.catalog,
                          1,
                          reciter: reciter,
                        ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('تشغيل'),
                  ),
                ),
                SizedBox(width: 8.w),
                AppIconButton(
                  tooltip: 'تشغيل عشوائي',
                  variant: AppIconButtonVariant.outlined,
                  size: 48.r,
                  onPressed: _shuffle,
                  icon: Icons.shuffle_rounded,
                ),
                SizedBox(width: 8.w),
                _ChooseReciterButton(reciter: reciter),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
          sliver: SliverToBoxAdapter(
            child: UmmahSearchField(
              controller: _query,
              hint: 'ابحث في السور',
              onChanged: (value) => setState(() => _filter = value),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
          sliver: SliverToBoxAdapter(
            child: Text(
              '${toArabicDigits('${surahs.length}')} سورة متاحة',
              style: TextStyles.sectionTitle.copyWith(
                color: palette.primaryText,
              ),
            ),
          ),
        ),
        if (surahs.isEmpty)
          const UmmahEmptySliver(title: 'لا توجد سورة بهذا الاسم')
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
            sliver: SliverList.builder(
              itemCount: surahs.length,
              itemBuilder: (context, index) {
                final surah = surahs[index];
                return HubSurahTile(
                  surah: surah,
                  reciter: reciter,
                  onTap:
                      () => HubNavigation.play(
                        context,
                        widget.catalog,
                        surah.number,
                        reciter: reciter,
                      ),
                  onAction:
                      (action) => HubNavigation.onSurahAction(
                        context,
                        widget.catalog,
                        surah,
                        action,
                        reciter: reciter,
                      ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _shuffle() {
    final listen = context.read<QuranListenCubit>();
    if (!listen.state.preferences.shuffle) listen.toggleShuffle();
    HubNavigation.play(
      context,
      widget.catalog,
      Random().nextInt(114) + 1,
      reciter: widget.reciter,
    );
  }
}

/// The reciter's portrait and name on the header surface.
class _ReciterHeader extends StatelessWidget {
  const _ReciterHeader({required this.reciter});

  final HubReciter reciter;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return DecoratedBox(
      decoration: AppSurfaces.header(
        palette,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.lg.r),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 20.h),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppIconButton(
                  tooltip: 'رجوع',
                  icon: Icons.arrow_back_rounded,
                  variant: AppIconButtonVariant.glass,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              ReciterAvatar(reciter: reciter, size: 112.r, ring: true),
              _PortraitCredit(reciterId: reciter.id),
              SizedBox(height: 4.h),
              Text(
                reciter.displayName,
                textAlign: TextAlign.center,
                style: TextStyles.sectionTitle.copyWith(
                  color: palette.onHeader,
                ),
              ),
              Text(
                reciter.name,
                textDirection: TextDirection.ltr,
                style: TextStyles.caption.copyWith(
                  color: palette.onHeaderMuted,
                ),
              ),
              SizedBox(height: 12.h),
              AppBadge(
                icon: Icons.mic_rounded,
                label:
                    reciter.style == ReciterStyle.mujawwad
                        ? 'تلاوة مجوّدة'
                        : 'تلاوة مرتّلة',
                background: palette.onHeader.withValues(alpha: 0.14),
                foreground: palette.onHeader,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChooseReciterButton extends StatelessWidget {
  const _ChooseReciterButton({required this.reciter});

  final HubReciter reciter;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final chosen = context.select<QuranListenCubit, bool>(
      (cubit) => cubit.state.preferences.reciterId == reciter.id,
    );
    return AppIconButton(
      tooltip: chosen ? 'قارئك المختار' : 'اختياره قارئاً لك',
      variant:
          chosen ? AppIconButtonVariant.tonal : AppIconButtonVariant.outlined,
      size: 48.r,
      onPressed:
          chosen
              ? null
              : () async {
                final saved = await context
                    .read<QuranListenCubit>()
                    .selectReciter(reciter);
                if (!context.mounted) return;
                if (saved) {
                  showInfoSnackbar(
                    context,
                    'أصبح ${reciter.displayName} قارئك',
                  );
                } else {
                  showErrorSnackbar(context, 'تعذر حفظ اختيارك لمرة قادمة');
                }
              },
      // The chosen heart keeps its full colour though it cannot be tapped.
      child:
          chosen
              ? Icon(Icons.favorite_rounded, color: palette.purpleText)
              : const Icon(Icons.favorite_border_rounded),
    );
  }
}

/// A curated collection of surahs to play in order or shuffled.
class SurahCollectionScreen extends StatelessWidget {
  const SurahCollectionScreen({super.key, required this.collectionId});

  final String collectionId;

  @override
  Widget build(BuildContext context) {
    final collection =
        SurahCollection.all.where((c) => c.id == collectionId).firstOrNull;
    if (collection == null) {
      return const UmmahScreen(
        title: 'مجموعة',
        slivers: [UmmahEmptySliver(title: 'هذه المجموعة غير متاحة')],
      );
    }
    return UmmahScreen(
      title: collection.title,
      subtitle: collection.subtitle,
      slivers: [
        BlocBuilder<QuranCatalogCubit, HubLoad<QuranCatalog>>(
          builder:
              (context, state) => switch (state) {
                HubLoaded(:final data) => _CollectionBody(
                  catalog: data,
                  collection: collection,
                ),
                HubLoadFailed(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: context.read<QuranCatalogCubit>().load,
                ),
                HubLoading() => const UmmahLoadingSliver(),
              },
        ),
      ],
    );
  }
}

class _CollectionBody extends StatelessWidget {
  const _CollectionBody({required this.catalog, required this.collection});

  final QuranCatalog catalog;
  final SurahCollection collection;

  @override
  Widget build(BuildContext context) {
    final surahs = [
      for (final number in collection.surahs)
        if (catalog.surah(number) case final surah?) surah,
    ];
    // Who the collection plays by, as HubNavigation.play picks them; the
    // rows redraw when the listener picks another.
    context.select<QuranListenCubit, int>(
      (cubit) => cubit.state.preferences.reciterId,
    );
    final reciter = HubNavigation.preferredReciter(context, catalog);
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(16.r),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        surahs.isEmpty
                            ? null
                            : () => HubNavigation.play(
                              context,
                              catalog,
                              surahs.first.number,
                              queue: collection.surahs,
                            ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('تشغيل الكل'),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        surahs.isEmpty
                            ? null
                            : () {
                              final listen = context.read<QuranListenCubit>();
                              if (!listen.state.preferences.shuffle) {
                                listen.toggleShuffle();
                              }
                              HubNavigation.play(
                                context,
                                catalog,
                                collection.surahs[Random().nextInt(
                                  collection.surahs.length,
                                )],
                                queue: collection.surahs,
                              );
                            },
                    icon: const Icon(Icons.shuffle_rounded),
                    label: const Text('عشوائي'),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: SliverList.builder(
            itemCount: surahs.length,
            itemBuilder: (context, index) {
              final surah = surahs[index];
              return HubSurahTile(
                surah: surah,
                reciter: reciter,
                onTap:
                    () => HubNavigation.play(
                      context,
                      catalog,
                      surah.number,
                      queue: collection.surahs,
                    ),
                onAction:
                    (action) => HubNavigation.onSurahAction(
                      context,
                      catalog,
                      surah,
                      action,
                      queue: collection.surahs,
                    ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PortraitCredit extends StatelessWidget {
  const _PortraitCredit({required this.reciterId});

  final int reciterId;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ReciterPhotosCubit, ReciterPhotos, ReciterPortrait?>(
      selector: (state) => state.portraitOf(reciterId),
      builder: (context, portrait) {
        if (portrait == null) return const SizedBox.shrink();
        return TextButton(
          style: TextButton.styleFrom(
            foregroundColor: AppPaletteOverride.of(context).onHeaderMuted,
            textStyle: TextStyles.caption,
          ),
          onPressed:
              () => showDialog<void>(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: const Text('مصدر الصورة'),
                      content: Text('${portrait.artist}\n${portrait.license}'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('إغلاق'),
                        ),
                        Link(
                          uri: Uri.parse(portrait.sourceUrl),
                          target: LinkTarget.blank,
                          builder:
                              (context, followLink) => TextButton(
                                onPressed: followLink,
                                child: const Text('صفحة الصورة والترخيص'),
                              ),
                        ),
                      ],
                    ),
              ),
          child: const Text('مصدر الصورة'),
        );
      },
    );
  }
}
