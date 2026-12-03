import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/empty_search_state.dart';
import 'package:mishkat_almasabih/core/widgets/error_dialg.dart';
import 'package:mishkat_almasabih/core/widgets/hadith_card_shimer.dart';
import 'package:mishkat_almasabih/features/ahadith/presentation/ui/widgets/chapter_ahadith_card.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/ui/screens/hadith_details_screen.dart';
import 'package:mishkat_almasabih/features/search_with_filters/presentation/logic/search_with_filters_cubit.dart';

class FilterSerchResultScreen extends StatelessWidget {
  const FilterSerchResultScreen({super.key, required this.searchQuery});
  final String? searchQuery;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsManager.secondaryBackground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              DetailHeader(
                title: "نتائج البحث عن",
                subtitle: searchQuery ?? "",
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(child: SizedBox(height: 10.h)),
                    BlocBuilder<SearchWithFiltersCubit, SearchWithFiltersState>(
                      builder: (context, state) {
                        if (state is SearchWithFiltersLoading) {
                          return SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => const HadithCardShimmer(),
                              childCount: 6,
                            ),
                          );
                        } else if (state is SearchWithFiltersSuccess) {
                          final hadiths = state.results;
                          if (hadiths.isEmpty) {
                            return const EmptySliverState();
                          }

                          return SliverList.separated(
                            itemCount: hadiths.length,
                            separatorBuilder:
                                (_, __) => const SizedBox.shrink(),
                            itemBuilder: (context, index) {
                              final hadith = hadiths[index];
                              return GestureDetector(
                                onTap:
                                    () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => HadithDetailScreen(
                                              isBookMark: false,
                                              showNavigation: false,

                                              isLocal: false,
                                              chapterNumber:
                                                  hadith
                                                      .chapter
                                                      ?.chapterNumber ??
                                                  '',
                                              bookSlug:
                                                  hadith.book?.bookSlug ?? '',
                                              bookName:
                                                  hadith.book?.bookName ?? '',
                                              author:
                                                  hadith.book?.writerName ?? '',
                                              chapter:
                                                  hadith
                                                      .chapter
                                                      ?.chapterArabic ??
                                                  '',
                                              hadithNumber:
                                                  hadith.hadithNumber ?? '',
                                              hadithText:
                                                  hadith.hadithArabic ?? '',
                                              narrator:
                                                  hadith.book?.aboutWriter ??
                                                  '',
                                              grade: hadith.status ?? '',
                                              authorDeath:
                                                  hadith.book?.writerDeath ??
                                                  '',
                                            ),
                                      ),
                                    ),
                                child: ChapterAhadithCard(
                                  bookName: hadith.book?.bookName ?? '',
                                  number: hadith.hadithNumber ?? '',
                                  text: hadith.hadithArabic ?? '',
                                  narrator: hadith.book?.writerName ?? '',
                                  grade: hadith.status ?? '${index + 1}',
                                  reference:
                                      hadith.chapter?.chapterArabic ?? '',
                                ),
                              );
                            },
                          );
                        } else if (state is SearchWithFiltersFailure) {
                          return SliverToBoxAdapter(
                            child: ErrorState(error: state.errMessage),
                          );
                        }

                        return SliverToBoxAdapter(child: SizedBox.shrink());
                      },
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 24.h)),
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
