import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/empty_search_state.dart';
import 'package:mishkat_almasabih/core/widgets/hadith_card_shimer.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/ahadith/presentation/ui/widgets/chapter_ahadith_card.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/add_bookmark/add_cubit_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/collections/get_collections_bookmark_cubit.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/presentation/logic/enhanced_search_cubit.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/presentation/ui/screens/hadith_result_details.dart';

/// Explained hadiths matching a free-text search.
class PublicSearchResult extends StatelessWidget {
  const PublicSearchResult({super.key, required this.searchQuery});
  final String? searchQuery;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsManager.secondaryBackground,
        body: SafeArea(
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
                    BlocBuilder<EnhancedSearchCubit, EnhancedSearchState>(
                      builder: (context, state) {
                        if (state is EnhancedSearchLoading) {
                          return SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => const HadithCardShimmer(),
                              childCount: 6,
                            ),
                          );
                        } else if (state is EnhancedSearchLoaded) {
                          final hadiths = state.results;
                          if (hadiths.isEmpty) {
                            return const SliverToBoxAdapter(
                              child: Center(
                                child: EmptyState(
                                  subtitle: 'حاول تغيير كلمات البحث',
                                ),
                              ),
                            );
                          }

                          return SliverList.builder(
                            itemCount: hadiths.length,
                            itemBuilder: (context, index) {
                              final hadith = hadiths[index];
                              return GestureDetector(
                                onTap:
                                    () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => MultiBlocProvider(
                                              providers: [
                                                BlocProvider(
                                                  create:
                                                      (context) =>
                                                          getIt<
                                                              GetCollectionsBookmarkCubit
                                                            >()
                                                            ..getBookMarkCollections(),
                                                ),
                                                BlocProvider(
                                                  create:
                                                      (context) =>
                                                          getIt<
                                                            AddCubitCubit
                                                          >(),
                                                ),
                                              ],
                                              child: HadithResultDetails(
                                                enhancedHadithModel: hadith,
                                              ),
                                            ),
                                      ),
                                    ),
                                child: ChapterAhadithCard(
                                  number: hadith.id ?? '',
                                  text: hadith.hadeeth ?? '',
                                  narrator: hadith.attribution ?? '',
                                  grade: hadith.grade ?? '${index + 1}',
                                  reference: hadith.reference ?? '',
                                ),
                              );
                            },
                          );
                        } else if (state is EnhancedSearchError) {
                          return SliverToBoxAdapter(
                            child: StateMessage.error(
                              message: state.message,
                              onRetry:
                                  () => context
                                      .read<EnhancedSearchCubit>()
                                      .fetchEnhancedSearchResults(
                                        searchQuery ?? '',
                                      ),
                            ),
                          );
                        }

                        return const SliverToBoxAdapter(
                          child: SizedBox.shrink(),
                        );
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
