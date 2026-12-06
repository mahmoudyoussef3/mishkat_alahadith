import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_text_fold.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/hub_catalog.dart';
import '../../../domain/entities/surah_collection.dart';
import '../../../domain/services/surah_filter.dart';
import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/common/hub_load.dart';
import '../../logic/listen/quran_listen_cubit.dart';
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
      headerBottom: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 728),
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
      onRefresh: context.read<QuranCatalogCubit>().load,
      slivers: [
        BlocBuilder<QuranCatalogCubit, HubLoad<QuranCatalog>>(
          builder:
              (context, state) => switch (state) {
                HubLoaded(:final data) || HubLoading(previous: final data?) =>
                  switch (_filter(data.reciters)) {
                    [] => const UmmahEmptySliver(
                      title: 'لا يوجد قارئ بهذا الاسم',
                    ),
                    final reciters => SliverPadding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        16.w,
                        12.h,
                        16.w,
                        0,
                      ),
                      sliver: SliverList.separated(
                        itemCount: reciters.length,
                        separatorBuilder:
                            (_, _) => Divider(height: 1, color: palette.border),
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
                                (context, selected) => _ReciterDirectoryRow(
                                  reciter: reciter,
                                  selected: selected,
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

/// A directory entry that gives the reciter's name room to wrap.
class _ReciterDirectoryRow extends StatelessWidget {
  const _ReciterDirectoryRow({required this.reciter, required this.selected});

  final HubReciter reciter;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final style = reciter.style == ReciterStyle.mujawwad ? 'مجوّد' : 'مرتّل';
    final subtitle = selected ? 'قارئك · $style' : style;
    final radius = BorderRadius.circular(AppRadius.md.r);

    return Material(
      color:
          selected
              ? (palette.isDark ? palette.primarySoft : palette.goldSoft)
              : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => HubNavigation.openReciter(context, reciter),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(10.w, 10.h, 12.w, 10.h),
          child: Row(
            children: [
              ExcludeSemantics(
                child: ReciterAvatar(reciter: reciter, size: 52.r),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reciter.displayName,
                      style: TextStyles.titleMedium.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      style: TextStyles.caption.copyWith(
                        color:
                            selected
                                ? palette.purpleText
                                : palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18.r,
                color: palette.purpleText,
              ),
            ],
          ),
        ),
      ),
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
    // Room for the mini player, which floats over this page while it plays.
    final bottom = MediaQuery.paddingOf(context).bottom;
    // Surahs play from here without opening the full player, and the mini
    // player stands down on a failure: the reason is told here instead.
    return BlocListener<QuranListenCubit, QuranListenState>(
      listenWhen: (a, b) => b is ListenFailure && a is! ListenFailure,
      listener: (context, state) {
        if (state is ListenFailure) showErrorSnackbar(context, state.message);
      },
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          _ReciterHero(reciter: reciter),
          SliverToBoxAdapter(child: _ReciterSubtitle(reciter: reciter)),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIconButton(
                    tooltip: 'تشغيل عشوائي',
                    variant: AppIconButtonVariant.outlined,
                    size: 52.r,
                    onPressed: _shuffle,
                    icon: Icons.shuffle_rounded,
                  ),
                  SizedBox(width: 16.w),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: Size(148.w, 52.r),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => _play(1),
                    icon: Icon(Icons.play_arrow_rounded, size: 26.r),
                    label: const Text('تشغيل'),
                  ),
                  SizedBox(width: 16.w),
                  _ChooseReciterButton(reciter: reciter),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
            sliver: SliverToBoxAdapter(
              child: Text(
                '${arabicCount(surahs.length, ArabicNoun.surah)} '
                        '${surahs.length > 2 ? 'مسجّلة' : ''}'
                    .trim(),
                style: TextStyles.sectionTitle.copyWith(
                  color: palette.primaryText,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
            sliver: SliverToBoxAdapter(
              child: UmmahSearchField(
                controller: _query,
                hint: 'ابحث في السور',
                onChanged: (value) => setState(() => _filter = value),
              ),
            ),
          ),
          if (surahs.isEmpty)
            const UmmahEmptySliver(title: 'لا توجد سورة بهذا الاسم')
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h + bottom),
              sliver: SliverList.builder(
                itemCount: surahs.length,
                itemBuilder: (context, index) {
                  final surah = surahs[index];
                  return HubSurahTile(
                    surah: surah,
                    reciter: reciter,
                    onTap: () => _play(surah.number),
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
      ),
    );
  }

  /// Plays [surah] and stays on the page: the mini player takes it from
  /// there, and opens the full player when tapped.
  void _play(int surah) => HubNavigation.play(
    context,
    widget.catalog,
    surah,
    reciter: widget.reciter,
    openPlayer: false,
  );

  void _shuffle() {
    final listen = context.read<QuranListenCubit>();
    if (!listen.state.preferences.shuffle) listen.toggleShuffle();
    _play(Random().nextInt(114) + 1);
  }
}

/// The reciter's portrait across the top of the page, under the status
/// bar, fading into the page with their name over it; as the list scrolls
/// it folds into a bar with their name.
class _ReciterHero extends StatelessWidget {
  const _ReciterHero({required this.reciter});

  final HubReciter reciter;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final media = MediaQuery.of(context);
    final width = media.size.width;
    final height = min(width * 0.95, media.size.height * 0.55);
    final collapsedHeight = kToolbarHeight + media.padding.top;
    final page = palette.secondaryBackground;
    return SliverAppBar(
      pinned: true,
      expandedHeight: height,
      automaticallyImplyLeading: false,
      backgroundColor: page,
      surfaceTintColor: Colors.transparent,
      foregroundColor: palette.primaryText,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          // Over the photo the status bar and the back button are light;
          // folded onto the page they take the page's ink.
          final folded = constraints.maxHeight <= collapsedHeight + 24;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value:
                folded && !palette.isDark
                    ? SystemUiOverlayStyle.dark
                    : SystemUiOverlayStyle.light,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FlexibleSpaceBar(
                  centerTitle: true,
                  expandedTitleScale: 1.5,
                  titlePadding: EdgeInsetsDirectional.fromSTEB(
                    64.w,
                    0,
                    64.w,
                    14.h,
                  ),
                  title: Text(
                    reciter.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyles.titleLarge.copyWith(
                      color: palette.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Stops just short of the edge, where the fade below
                      // is already solid page: a photo reaching the very
                      // edge shows as a seam under the name.
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        bottom: 2,
                        child: ColoredBox(
                          color: palette.heroBackground,
                          child: ReciterPhoto(
                            reciter: reciter,
                            width: width,
                            height: height - 2,
                            fallback: _HeroInitial(reciter: reciter),
                          ),
                        ),
                      ),
                      // A shade under the status bar and the back button.
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0, 0.3],
                            colors: [Color(0x73000000), Color(0x00000000)],
                          ),
                        ),
                      ),
                      // The photo fading into the page beneath the name.
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            // Solid page well before the edge, so no seam
                            // of the photo shows under the name.
                            stops: const [0.45, 0.8, 0.96],
                            colors: [
                              page.withValues(alpha: 0),
                              page.withValues(alpha: 0.82),
                              page,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: media.padding.top + 6.h,
                  start: 12.w,
                  child: AppIconButton(
                    tooltip: 'رجوع',
                    icon: Icons.arrow_back_rounded,
                    variant:
                        folded
                            ? AppIconButtonVariant.plain
                            : AppIconButtonVariant.glass,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A reciter without a portrait: their initial, large, on the header.
class _HeroInitial extends StatelessWidget {
  const _HeroInitial({required this.reciter});

  final HubReciter reciter;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return DecoratedBox(
      // Indigo easing into the soft tint, so the fade into the page below
      // passes through the brand's hues rather than grey.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.heroBackground,
            palette.primaryPurple,
            palette.primarySoft,
          ],
        ),
      ),
      child: Align(
        alignment: const Alignment(0, -0.2),
        child: Text(
          reciterInitial(reciter),
          style: TextStyles.arabicTitle.copyWith(
            fontSize: 140.sp,
            color: palette.goldBright,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

/// How the reciter recites, under their name.
class _ReciterSubtitle extends StatelessWidget {
  const _ReciterSubtitle({required this.reciter});

  final HubReciter reciter;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final style =
        reciter.style == ReciterStyle.mujawwad
            ? 'تلاوة مجوّدة'
            : 'تلاوة مرتّلة';
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mic_rounded, size: 18.r, color: palette.primaryGold),
          SizedBox(width: 4.w),
          Text(
            style,
            style: TextStyles.labelLarge.copyWith(color: palette.secondaryText),
          ),
          if (reciter.name != reciter.displayName) ...[
            Text(
              '  ·  ',
              style: TextStyles.labelLarge.copyWith(color: palette.gray),
            ),
            Flexible(
              child: Text(
                reciter.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                style: TextStyles.labelLarge.copyWith(
                  color: palette.secondaryText,
                ),
              ),
            ),
          ],
        ],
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
      size: 52.r,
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
