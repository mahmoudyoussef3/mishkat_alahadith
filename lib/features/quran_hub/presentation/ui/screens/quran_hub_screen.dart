import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/screen_title_header.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/ui/widgets/home_wird_card.dart';

import '../../logic/catalog/quran_hub_cubits.dart';
import '../../logic/common/hub_load.dart';
import '../../logic/reminders/collection_reminders_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/home/hub_featured_ayah_card.dart';
import '../widgets/home/hub_home_sections.dart';
import '../widgets/home/hub_reading_actions.dart';

/// Supplies the Quran hub's state for both the tab and the standalone route.
class QuranHubEntry extends StatelessWidget {
  const QuranHubEntry({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<QuranCatalogCubit>()..load()),
      BlocProvider(create: (_) => getIt<FeaturedAyahCubit>()..load()),
      BlocProvider(create: (_) => getIt<CollectionRemindersCubit>()..load()),
    ],
    child: const QuranHubScreen(),
  );
}

/// Entry point for the offline Mushaf, recitation, and Quran study tools.
///
/// Expects [QuranCatalogCubit], [FeaturedAyahCubit] and
/// [CollectionRemindersCubit] from [QuranHubEntry], and the app-wide
/// [QuranListenCubit].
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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: RefreshIndicator(
                color: palette.primaryPurple,
                onRefresh:
                    () => Future.wait([
                      context.read<QuranCatalogCubit>().load(),
                      context.read<FeaturedAyahCubit>().load(),
                    ]),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    const SliverToBoxAdapter(child: _HubHeader()),
                    SliverPadding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        16.w,
                        8.h,
                        16.w,
                        0,
                      ),
                      sliver: const SliverToBoxAdapter(
                        child: HubReadingActions(),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        16.w,
                        16.h,
                        16.w,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: DecoratedBox(
                          decoration: AppSurfaces.card(
                            palette,
                            radius: AppRadius.lg.r,
                            shadow: false,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            child: const HomeWirdCard(
                              embedded: true,
                              listeningRoute: Routes.quranHubReciters,
                            ),
                          ),
                        ),
                      ),
                    ),
                    BlocBuilder<QuranCatalogCubit, HubLoad<QuranCatalog>>(
                      builder:
                          (context, state) => switch (state) {
                            HubLoaded(:final data) ||
                            HubLoading(
                              previous: final data?,
                            ) => HubListeningSections(catalog: data),
                            HubLoading() => const UmmahLoadingSliver(count: 4),
                            HubLoadFailed(:final message) => UmmahErrorSliver(
                              message: message,
                              onRetry: context.read<QuranCatalogCubit>().load,
                            ),
                          },
                    ),
                    SliverPadding(
                      padding: EdgeInsetsDirectional.only(top: 20.h),
                      sliver: const SliverToBoxAdapter(
                        child: HubFeaturedAyahCard(),
                      ),
                    ),
                    const SliverToBoxAdapter(child: HubCollectionsGrid()),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 24.h + MediaQuery.paddingOf(context).bottom,
                      ),
                    ),
                  ],
                ),
              ),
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
    final player = AppIconButton(
      tooltip: 'مشغّل القرآن',
      icon: Icons.graphic_eq_rounded,
      variant: AppIconButtonVariant.tonal,
      onPressed: () => HubNavigation.openPlayer(context),
    );
    if (EmbeddedScreenScope.isEmbedded(context)) {
      return ScreenTitleHeader(title: 'القرآن الكريم', trailing: player);
    }
    return DetailHeader(
      title: 'القرآن الكريم',
      showDivider: false,
      actions: [player],
    );
  }
}
