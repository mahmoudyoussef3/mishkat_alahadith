import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/widgets/section_header.dart';
import 'package:mishkat_almasabih/features/hadith_daily/presentation/logic/daily_hadith_cubit.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/daily_hadith_card.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_header.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_categories_tile.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_prayer_strip.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_quran_section.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_tools_section.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/top_books_section.dart';
import 'package:mishkat_almasabih/features/library/presentation/logic/library_statistics/get_library_statistics_cubit.dart';
import 'package:mishkat_almasabih/features/random_ahadith/presentation/logic/random_ahadith_cubit.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/ui/widgets/home_wird_card.dart';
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

  /// A title between two blocks of Home, in the list's own gutters.
  static Widget _sectionHeader(String title) =>
      SectionHeader(title: title, padding: EdgeInsets.fromLTRB(0, 22.h, 0, 10.h));

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ColorsManager.secondaryBackground,
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(20.w, 12.h, 20.w, 0),
                sliver: SliverList.list(
                  children: [
                    const HomeHeader(),
                    SizedBox(height: 16.h),
                    const HomePrayerStrip(),
                    SizedBox(height: 12.h),
                    // Today's goals first: what the reader came to do.
                    const HomeWirdCard(),
                    SizedBox(height: 16.h),
                    const HomeQuranSection(),
                    _sectionHeader('الأحاديث النبوية'),
                    const HadithOfTheDayCard(),
                    SizedBox(height: 12.h),
                    const HomeCategoriesTile(),
                    SizedBox(height: 16.h),
                    const HomeToolsSection(),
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
    );
  }
}
