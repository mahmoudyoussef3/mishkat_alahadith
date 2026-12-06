import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/widgets/section_header.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/ui/widgets/hadith_categories_entry_card.dart';
import 'package:mishkat_almasabih/features/hadith_daily/presentation/logic/daily_hadith_cubit.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/daily_hadith_card.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_header.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_prayer_strip.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_quran_section.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_tools_section.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/top_books_section.dart';
import 'package:mishkat_almasabih/features/library/presentation/logic/library_statistics/get_library_statistics_cubit.dart';
import 'package:mishkat_almasabih/features/random_ahadith/presentation/logic/random_ahadith_cubit.dart';
import 'package:mishkat_almasabih/features/random_ahadith/presentation/ui/widgets/random_ahadith_bloc_builder.dart';

/// Home tab. Lives inside the app shell, which supplies the Scaffold (and
/// its drawer) and the cubits this screen reads.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(BuildContext context) => Future.wait([
    context.read<DailyHadithCubit>().load(),
    context.read<RandomAhadithCubit>().emitRandomStats(),
    context.read<GetLibraryStatisticsCubit>().emitGetStatisticsCubit(),
  ]);

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return ColoredBox(
      color: palette.secondaryBackground,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsetsDirectional.fromSTEB(16.w, 8.h, 16.w, 0),
                    sliver: SliverList.list(
                      children: [
                        const HomeHeader(),
                        SizedBox(height: 16.h),
                        const HomePrayerStrip(),
                        SizedBox(height: 24.h),
                        const HomeQuranSection(showDailyProgress: true),
                        SizedBox(height: 24.h),
                        const HomeToolsSection(),
                        SizedBox(height: 24.h),
                        SectionHeader(
                          title: 'السُّنَّة النبوية',
                          padding: EdgeInsets.only(bottom: 8.h),
                        ),
                        const HadithOfTheDayCard(),
                        SizedBox(height: 8.h),
                        const HadithCategoriesEntryCard(compact: true),
                      ],
                    ),
                  ),
                  const TopBooksSection(),
                  const RandomAhadithBlocBuilder(),
                  SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
