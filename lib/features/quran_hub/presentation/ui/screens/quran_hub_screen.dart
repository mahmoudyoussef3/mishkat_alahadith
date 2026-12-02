import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/ui/widgets/home_wird_card.dart';

import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/common/hub_load.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/home/hub_featured_ayah_card.dart';
import '../widgets/home/hub_home_sections.dart';
import '../widgets/home/hub_surah_index.dart';

/// The Quran's front door, after Quranify: an ayah to reflect on, the
/// listener's reciter with "continue listening", the reciters, curated
/// collections, the study tools, and every surah.
///
/// Expects [QuranCatalogCubit] and [FeaturedAyahCubit] from its route and
/// the app-wide [QuranListenCubit].
class QuranHubScreen extends StatelessWidget {
  const QuranHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: palette.secondaryBackground,
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: palette.primaryPurple,
            onRefresh:
                () => Future.wait([
                  context.read<QuranCatalogCubit>().load(),
                  context.read<FeaturedAyahCubit>().load(),
                ]),
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                const SliverToBoxAdapter(child: _HubHeader()),
                const SliverToBoxAdapter(child: _HubQuickActions()),
                const SliverToBoxAdapter(child: HubFeaturedAyahCard()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: const HomeWirdCard(
                      listeningRoute: Routes.quranHubReciters,
                    ),
                  ),
                ),
                BlocBuilder<QuranCatalogCubit, HubLoad<QuranCatalog>>(
                  builder:
                      (context, state) => switch (state) {
                        HubLoaded(:final data) ||
                        HubLoading(
                          previous: final data?,
                        ) => HubHomeSections(catalog: data),
                        HubLoading() => const UmmahLoadingSliver(count: 4),
                        HubLoadFailed(:final message) => UmmahErrorSliver(
                          message: message,
                          onRetry: context.read<QuranCatalogCubit>().load,
                        ),
                      },
                ),
                BlocBuilder<QuranCatalogCubit, HubLoad<QuranCatalog>>(
                  buildWhen: (a, b) => a.dataOrNull != b.dataOrNull,
                  builder:
                      (context, state) => switch (state.dataOrNull) {
                        final catalog? => HubSurahIndex(catalog: catalog),
                        null => const SliverToBoxAdapter(),
                      },
                ),
                SliverToBoxAdapter(child: SizedBox(height: 32.h)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HubHeader extends StatelessWidget {
  const _HubHeader();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 8.h, 16.w, 8.h),
      child: Row(
        children: [
          AppIconButton(
            tooltip: 'رجوع',
            icon: Icons.arrow_back_rounded,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'القرآن الكريم',
                    style: TextStyles.screenTitle.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                ),
                Text(
                  'استمع · اقرأ · تدبّر',
                  style: TextStyles.caption.copyWith(
                    color: palette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          AppIconButton(
            tooltip: 'مشغّل القرآن',
            icon: Icons.graphic_eq_rounded,
            variant: AppIconButtonVariant.tonal,
            onPressed: () => HubNavigation.openPlayer(context),
          ),
        ],
      ),
    );
  }
}

class _HubQuickActions extends StatelessWidget {
  const _HubQuickActions();

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<QuranCatalogCubit>().state.dataOrNull;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 12.h),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed:
                  catalog == null
                      ? null
                      : () async {
                        final selected = await showSurahPicker(
                          context,
                          catalog.surahs,
                        );
                        if (context.mounted && selected != null) {
                          HubNavigation.openReader(context, selected.number);
                        }
                      },
              icon: const Icon(Icons.menu_book_rounded),
              label: const Text('قراءة السور'),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: OutlinedButton.icon(
              onPressed:
                  () =>
                      Navigator.of(context).pushNamed(Routes.quranHubReciters),
              icon: const Icon(Icons.headphones_rounded),
              label: const Text('القرّاء'),
            ),
          ),
          SizedBox(width: 8.w),
          AppIconButton(
            tooltip: 'المصحف دون اتصال',
            icon: Icons.offline_pin_outlined,
            onPressed:
                () => Navigator.of(context).pushNamed(Routes.offlineMushaf),
          ),
        ],
      ),
    );
  }
}
