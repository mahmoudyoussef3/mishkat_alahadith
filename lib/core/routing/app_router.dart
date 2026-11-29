import 'dart:developer';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/features/about_us/presentation/ui/screens/about_us_screen.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/categories/categories_cubit.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/hadith_by_category/ahadith_by_category_cubit.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/ui/screens/ahadith_categories_screen.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/ui/category_style.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/ui/screens/categories_screen.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/logic/signup_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_home/azkar_home_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_reader/azkar_reader_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/models/azkar_reader_args.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/screens/azkar_home_screen.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/ui/screens/azkar_reader_screen.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/ui/screens/signup_screen.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/add_bookmark/add_cubit_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/collections/get_collections_bookmark_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/delete_bookmark/delete_cubit_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/get_bookmarks/user_bookmarks_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/screens/bookmark_screen.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/logic/cubit/chapters_cubit.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/ui/models/book_chapters_args.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/ui/screens/chapters_screen.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/features/hadith_daily/presentation/logic/daily_hadith_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_daily/presentation/ui/screen/daily_hadith_screen.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/ui/screens/hadith_details_screen.dart';
import 'package:mishkat_almasabih/features/library/presentation/logic/library_statistics/get_library_statistics_cubit.dart';
import 'package:mishkat_almasabih/features/main_navigation/presentation/logic/main_navigation_cubit.dart';
import 'package:mishkat_almasabih/features/main_navigation/presentation/ui/main_navigation_screen.dart';
import 'package:mishkat_almasabih/features/library/presentation/logic/library_books/library_books_cubit.dart';
import 'package:mishkat_almasabih/features/library/presentation/ui/screens/library_books_screen.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/logic/prayer_times_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/ui/prayer_times_screen.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/user_stats/user_stats_cubit.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/profile/profile_cubit.dart';
import 'package:mishkat_almasabih/features/profile/presentation/ui/profile_screen.dart';
import 'package:mishkat_almasabih/features/qiblah_finder/presentation/logic/qiblah_cubit.dart'
    show QiblahCubit;
import 'package:mishkat_almasabih/features/qiblah_finder/presentation/ui/qiblah_finder_screen.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_edition.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/audio/quran_audio_catalog_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/hizb_index/quran_hizb_index_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/mushaf_reader/mushaf_reader_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_editions/quran_editions_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_index/quran_index_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_search/quran_search_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/reflection/quran_reflection_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/surah_tafsir/surah_tafsir_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/tafsir_search/quran_tafsir_search_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/models/mushaf_reader_args.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/models/surah_tafsir_args.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/screens/mushaf_reader_screen.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/screens/quran_audio_screen.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/screens/quran_home_screen.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/screens/quran_search_screen.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/screens/surah_tafsir_screen.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/screens/tajweed_guide_screen.dart';
import 'package:mishkat_almasabih/features/remaining_questions/presentation/logic/cubit/remaining_questions_cubit.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/presentation/logic/enhanced_search_cubit.dart';
import 'package:mishkat_almasabih/features/search/search_history/presentation/logic/search_history_cubit.dart';
import 'package:mishkat_almasabih/features/search_with_filters/presentation/logic/search_with_filters_cubit.dart';
import 'package:mishkat_almasabih/features/search_with_filters/presentation/ui/screens/filter_serch_result_screen.dart';
import 'package:mishkat_almasabih/features/search_with_filters/presentation/ui/screens/search_with_filters_screen.dart';
import 'package:mishkat_almasabih/features/send_suggestion/presentation/ui/send_suggestion_screen.dart';
import 'package:mishkat_almasabih/features/send_suggestion/presentation/logic/send_suggestion_cubit.dart';
import 'package:mishkat_almasabih/features/serag/domain/entities/serag_hadith_context.dart';
import 'package:mishkat_almasabih/features/serag/presentation/logic/chat_history/chat_history_cubit.dart';
import 'package:mishkat_almasabih/features/serag/presentation/logic/serag/serag_cubit.dart';
import 'package:mishkat_almasabih/features/serag/presentation/ui/open_siraj.dart';
import 'package:mishkat_almasabih/features/serag/presentation/ui/serag_chat_screen.dart';
import 'package:mishkat_almasabih/features/hadith_analysis/presentation/logic/cubit/hadith_analysis_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_analysis/presentation/ui/siraj_analysis_args.dart';
import 'package:mishkat_almasabih/features/hadith_analysis/presentation/ui/siraj_analysis_screen.dart';
import '../../features/search/enhanced_public_search/presentation/ui/screens/public_search_result.dart';
import '../di/dependency_injection.dart';
import 'routes.dart';
import '../../features/authentication/login/presentation/logic/cubit/login_cubit.dart';
import '../../features/authentication/login/presentation/ui/screens/login_screen.dart';
import '../../features/onboarding/presentation/ui/onboarding_screen.dart';
import 'package:mishkat_almasabih/features/onboarding/presentation/logic/onboarding_cubit.dart';
import '../../features/splash/presentation/ui/splash_screen.dart';

import 'package:mishkat_almasabih/core/deep_links/ui/shared_link_hadith_screen.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/hadith_details/hadith_by_category_details_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_daily/asma_daily_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_home/asma_home_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_name_detail/asma_name_detail_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_random/asma_random_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_search/asma_search_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/models/asma_name_detail_args.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/screens/asma_name_detail_screen.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/ui/screens/asma_ul_husna_home_screen.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_categories/dua_categories_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_detail/dua_detail_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_list/dua_list_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_search/dua_search_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/random_dua/random_dua_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_category_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/models/dua_detail_args.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/screens/dua_category_screen.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/screens/dua_detail_screen.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/screens/dua_search_screen.dart';
import 'package:mishkat_almasabih/features/duas/presentation/ui/screens/duas_home_screen.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_collection/hadith_collection_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_collections/hadith_collections_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_detail/hadith_detail_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_search/hadith_search_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/random_hadith/random_hadith_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/models/hadith_collection_args.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/models/hadith_detail_args.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/models/hadith_search_args.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/screens/hadith_collection_screen.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/screens/hadith_explorer_detail_screen.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/screens/hadith_explorer_home_screen.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/screens/hadith_search_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/calendar_home/islamic_calendar_home_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/date_converter/date_converter_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/hijri_months/hijri_months_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/islamic_events/islamic_events_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/moon_phases/moon_phases_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/date_converter_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/hijri_months_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/islamic_calendar_home_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/islamic_events_screen.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/screens/moon_phases_screen.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/name_detail/name_detail_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_list/names_list_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_search/names_search_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/random_name/random_name_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/models/name_detail_args.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/screens/islamic_names_home_screen.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/ui/screens/name_detail_screen.dart';
import 'package:mishkat_almasabih/features/islamic_tools/presentation/ui/islamic_tools_screen.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/monthly_timetable/monthly_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/qibla/qibla_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/ramadan_timetable/ramadan_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_home/prayer_timetable_home_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/screens/monthly_timetable_screen.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/screens/prayer_timetable_home_screen.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/screens/ramadan_timetable_screen.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/catalog/quran_hub_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reader/surah_reader_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/search/hub_search_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_study_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/mutashabihat_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/surah_tafsir_reader_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/models/quran_hub_args.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/ayah_study_screen.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/hub_search_screen.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/hub_study_screens.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/listen_player_screen.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/mutashabihat_screens.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/quran_hub_screen.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/reciters_screens.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/surah_reader_screen.dart';
import 'package:mishkat_almasabih/features/ummah_api_status/presentation/logic/ummah_api_status_cubit.dart';
import 'package:mishkat_almasabih/features/ummah_api_status/presentation/ui/ummah_api_status_screen.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/agriculture_zakat/agriculture_zakat_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_calculator/zakat_calculator_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_guide/zakat_guide_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_home/zakat_home_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/screens/agriculture_zakat_screen.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/screens/zakat_calculator_screen.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/screens/zakat_guide_screen.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/ui/screens/zakat_home_screen.dart';

class AppRouter {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  void _logScreenView(String screenName) {
    analytics.logScreenView(screenName: screenName, screenClass: screenName);
  }

  Route? generateRoute(RouteSettings settings) {
    final String routeName = settings.name ?? '';

    if (routeName.startsWith('/api/hadith/')) {
      final id =
          routeName
              .split('/')
              .last
              .replaceAll('%C2%A0', '')
              .replaceAll('\u00A0', '')
              .trim();
      if (id.isNotEmpty) {
        _logScreenView('ShareHadithLink (Native)');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<HadithByCategoryDetailsCubit>()..fetchById(id),
                child: SharedLinkHadithScreen(hadithId: id),
              ),
        );
      }
    }

    if (routeName == '/') {
      return MaterialPageRoute(
        builder: (_) => Scaffold(backgroundColor: ColorsManager.secondaryBackground),
      );
    }

    switch (routeName) {
      case Routes.hadithDetail:
        _logScreenView('HadithDetail');
        final args = (settings.arguments as Map?) ?? {};
        return MaterialPageRoute(
          builder:
              (_) => HadithDetailScreen(
                hadithText: args['hadithText'] as String?,
                chapterNumber: (args['chapterNumber'] as String?) ?? '',
                narrator: args['narrator'] as String?,
                grade: args['grade'] as String?,
                bookName: args['bookName'] as String?,
                author: args['author'] as String?,
                chapter: args['chapter'] as String?,
                authorDeath: args['authorDeath'] as String?,
                hadithNumber: args['hadithNumber'] as String?,
                bookSlug: args['bookSlug'] as String?,
                isBookMark: false,
                isLocal: (args['isLocal'] as bool?) ?? false,
                showNavigation: true,
              ),
        );
      case Routes.splashScreen:
        _logScreenView('SplashScreen');
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case Routes.onBoardingScreen:
        _logScreenView('OnboardingScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => getIt<OnboardingCubit>(),
                child: const OnboardingScreen(),
              ),
        );
      case Routes.signupScreen:
        _logScreenView('SignupScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => getIt<SignupCubit>(),
                child: SignupScreen(),
              ),
        );
      case Routes.loginScreen:
        _logScreenView('LoginScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => getIt<LoginCubit>(),
                child: LoginScreen(),
              ),
        );
      case Routes.homeScreen:
      case Routes.mainNavigationScreen:
        _logScreenView(MainTab.home.analyticsName);
        return MaterialPageRoute(
          settings: settings,
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<MainNavigationCubit>()),
                  BlocProvider(
                    create:
                        (_) =>
                            getIt<GetLibraryStatisticsCubit>()
                              ..emitGetStatisticsCubit(),
                  ),
                  // Eager, so history is ready before the first search.
                  BlocProvider(
                    lazy: false,
                    create: (_) => getIt<SearchHistoryCubit>()..init(),
                  ),
                ],
                child: MainNavigationScreen(
                  onTabChanged: (tab) => _logScreenView(tab.analyticsName),
                ),
              ),
        );
      case Routes.searchScreen:
        _logScreenView('SearchScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (context) => getIt<SearchWithFiltersCubit>(),
                  ),
                  BlocProvider(
                    create: (context) => getIt<SearchHistoryCubit>()..init(),
                  ),

                  BlocProvider(create: (context) => getIt<GetBookmarksCubit>()),
                  BlocProvider(create: (context) => getIt<AddCubitCubit>()),
                ],
                child: const SearchWithFiltersScreen(),
              ),
        );
      case Routes.profileScreen:
        _logScreenView('ProfileScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (context) => getIt<ProfileCubit>()),
                  BlocProvider(create: (context) => getIt<UserStatsCubit>()),
                ],
                child: const ProfileScreen(),
              ),
        );

      case Routes.bookmarkScreen:
        _logScreenView('BookmarkScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create:
                        (_) => getIt<GetBookmarksCubit>()..getUserBookmarks(),
                  ),
                  BlocProvider(
                    create:
                        (_) =>
                            getIt<GetCollectionsBookmarkCubit>()
                              ..getBookMarkCollections(),
                  ),
                  BlocProvider(create: (_) => getIt<DeleteCubitCubit>()),
                ],
                child: const BookmarkScreen(),
              ),
        );
      case Routes.libraryScreen:
        _logScreenView('LibraryScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (context) => getIt<GetLibraryStatisticsCubit>(),
                  ),
                  BlocProvider(create: (context) => getIt<LibraryBooksCubit>()),
                ],
                child: const LibraryBooksScreen(),
              ),
        );

      case Routes.bookChaptersScreen:
        _logScreenView('BookChaptersScreen');
        final book = settings.arguments as BookChaptersArgs;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<ChaptersCubit>()
                          ..emitGetBookChapters(bookSlug: book.bookSlug),
                child: BookChaptersScreen(book: book),
              ),
        );
      case Routes.publicSearchSCreen:
        _logScreenView('publicSearchSCreen');

        final query = settings.arguments as String;
        log(query);

        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<EnhancedSearchCubit>()
                          ..fetchEnhancedSearchResults(query),

                child: PublicSearchResult(searchQuery: query),
              ),
        );

      case Routes.filterResultSearch:
        _logScreenView('FilterResultSearch');

        final query = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<SearchWithFiltersCubit>()..emitSearchWithFilters(
                          bookSlug: query['book'] ?? '',
                          category: query['category'] ?? '',
                          chapterNumber: query['chapter'] ?? '',
                          grade: query['grade'] ?? '',
                          narrator: query['narrator'] ?? '',
                          searchQuery: query['search'] ?? '',
                        ),
                child: FilterSerchResultScreen(
                  searchQuery: query['search'] ?? '',
                ),
              ),
        );

      case Routes.usersSuggestions:
        _logScreenView('UsersSuggestions');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => getIt<SendSuggestionCubit>(),
                child: const SuggestionForm(),
              ),
        );

      case Routes.hadithOfTheDay:
        _logScreenView('HadithOfTheDay');
        final args = settings.arguments;
        ExplainedHadith query;
        String title = 'حديث اليوم';
        String description = 'نص حديث نبوي شريف مع شرحه';

        if (args is ExplainedHadith) {
          query = args;
        } else if (args is Map<String, dynamic>) {
          query = args['model'] as ExplainedHadith;
          title = args['title'] as String? ?? title;
          description = args['description'] as String? ?? description;
        } else {
          return null;
        }

        return MaterialPageRoute(
          builder:
              (context) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (context) => getIt<DailyHadithCubit>()),
                  BlocProvider(create: (context) => getIt<AddCubitCubit>()),
                  BlocProvider(
                    create:
                        (context) =>
                            getIt<GetCollectionsBookmarkCubit>()
                              ..getBookMarkCollections(),
                  ),
                ],
                child: HadithDailyScreen(
                  dailyHadithModel: query,
                  title: title,
                  description: description,
                ),
              ),
        );
      case Routes.aboutUs:
        _logScreenView('AboutUsScreen');
        return MaterialPageRoute(builder: (_) => const AboutUsScreen());
      case Routes.serag:
        _logScreenView('SeragScreen');
        final chat = switch (settings.arguments) {
          final SeragChatArgs args => args,
          final SeragHadithContext hadith => SeragChatArgs(hadith: hadith),
          _ => null,
        };
        if (chat == null) return null;

        return MaterialPageRoute(
          builder:
              (context) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create:
                        (context) =>
                            getIt<RemainingQuestionsCubit>()
                              ..emitRemainingQuestions(),
                  ),

                  BlocProvider(create: (context) => getIt<SeragCubit>()),
                  BlocProvider(
                    create: (context) => getIt<ChatHistoryCubit>()..clearMessages(),
                  ),
                ],
                child: SeragChatScreen(args: chat),
              ),
        );

      case Routes.sirajAnalysis:
        _logScreenView('SirajAnalysisScreen');
        final analysis = settings.arguments as SirajAnalysisArgs;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (_) =>
                        getIt<HadithAnalysisCubit>()..analyzeHadith(
                          hadith: analysis.hadith,
                          attribution: analysis.attribution,
                          grade: analysis.grade,
                          reference: analysis.reference,
                        ),
                child: SirajAnalysisScreen(args: analysis),
              ),
        );

      case Routes.prayerTimesScreen:
        _logScreenView('PrayerTimesScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => getIt<PrayerTimesCubit>(),
                child: const PrayerTimesScreen(),
              ),
        );
      case Routes.qiblahFinder:
        _logScreenView('QiblahFinderScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => getIt<QiblahCubit>(),
                child: const QiblahFinderScreen(),
              ),
        );
      case Routes.quranScreen:
        _logScreenView('QuranScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (context) => getIt<QuranIndexCubit>()..load(),
                  ),
                  // Loaded only once the reader opens the ahzāb.
                  BlocProvider(
                    create: (context) => getIt<QuranHizbIndexCubit>(),
                  ),
                  BlocProvider(
                    create: (context) => getIt<QuranReflectionCubit>()..load(),
                  ),
                ],
                child: const QuranHomeScreen(),
              ),
        );
      case Routes.quranAudio:
        _logScreenView('QuranAudioScreen');
        return MaterialPageRoute(
          settings: settings,
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => getIt<QuranAudioCatalogCubit>()..load(),
                  ),
                  BlocProvider(
                    create:
                        (_) =>
                            getIt<QuranEditionsCubit>()
                              ..load(QuranEditionType.recitation),
                  ),
                ],
                child: const QuranAudioScreen(),
              ),
        );
      case Routes.mushafReader:
        _logScreenView('MushafReaderScreen');
        final args = switch (settings.arguments) {
          final MushafReaderArgs args => args,
          _ => const MushafReaderArgs(),
        };
        // The recitation is the app's, not the mushaf's: it plays on once
        // the mushaf is closed.
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<MushafReaderCubit>()..init(
                          initialPage: args.initialPage,
                          highlightAyahId: args.highlightAyahId,
                          surahNumber: args.surahNumber,
                        ),
                child: MushafReaderScreen(
                  initialPage: args.initialPage,
                  surahNumber: args.surahNumber,
                  recitation: args.recitation,
                ),
              ),
        );
      case Routes.quranSearch:
        _logScreenView('QuranSearchScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (context) => getIt<QuranSearchCubit>()),
                  BlocProvider(
                    create:
                        (context) => getIt<QuranTafsirSearchCubit>()..init(),
                  ),
                ],
                child: const QuranSearchScreen(),
              ),
        );
      case Routes.tajweedGuide:
        _logScreenView('TajweedGuideScreen');
        return MaterialPageRoute(builder: (_) => const TajweedGuideScreen());
      case Routes.surahTafsir:
        _logScreenView('SurahTafsirScreen');
        final args = switch (settings.arguments) {
          final SurahTafsirArgs args => args,
          _ => const SurahTafsirArgs(surahNumber: 1),
        };
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<SurahTafsirCubit>()
                          ..load(args.surahNumber, startAyah: args.startAyah),
                child: const SurahTafsirScreen(),
              ),
        );
      case Routes.azkarScreen:
        _logScreenView('AzkarScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => getIt<AzkarHomeCubit>()..load(),
                child: const AzkarHomeScreen(),
              ),
        );
      case Routes.azkarReader:
        _logScreenView('AzkarReaderScreen');
        final azkar = switch (settings.arguments) {
          final AzkarReaderArgs args => args,
          _ => null,
        };
        if (azkar == null) return null;
        // The recitations are the app's, not the chapter's: one plays on
        // once the chapter is closed.
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<AzkarReaderCubit>()
                          ..load(azkar.categoryId, zikrId: azkar.zikrId),
                child: AzkarReaderScreen(args: azkar),
              ),
        );
      case Routes.categoriesScreen:
        _logScreenView('CategoriesScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (context) => getIt<CategoriesCubit>()..getCategories(),
                child: const CategoriesScreen(),
              ),
        );
      case Routes.ahadithListScreen:
        _logScreenView('AhadithListScreen');
        final category = switch (settings.arguments) {
          final CategoryHadithsArgs args => args,
          final Map<String, dynamic> map => CategoryHadithsArgs(
            categoryId: map['categoryId'] as String,
            title: (map['categoryTitle'] as String?) ?? 'أحاديث التصنيف',
          ),
          _ => null,
        };
        if (category == null) return null;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<HadithByCategoryCubit>()
                          ..getAhadithByCategory(category.categoryId),
                child: AhadithListScreen(args: category),
              ),
        );
      case Routes.shareHadithLink:
        _logScreenView('ShareHadithLink');
        final hadithId = settings.arguments as String;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (context) =>
                        getIt<HadithByCategoryDetailsCubit>()
                          ..fetchById(hadithId),
                child: SharedLinkHadithScreen(hadithId: hadithId),
              ),
        );

      // ── UmmahAPI: Quran hub (Quranify-style) ─────────────────────────────
      case Routes.quranHub:
        _logScreenView('QuranHubScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<QuranCatalogCubit>()..load()),
                  BlocProvider(create: (_) => getIt<FeaturedAyahCubit>()..load()),
                ],
                child: const QuranHubScreen(),
              ),
        );
      case Routes.quranHubReciters:
        _logScreenView('QuranHubRecitersScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<QuranCatalogCubit>()..load(),
                child: const RecitersScreen(),
              ),
        );
      case Routes.quranHubReciter:
        _logScreenView('QuranHubReciterScreen');
        final reciter = switch (settings.arguments) {
          final ReciterArgs args => args,
          _ => null,
        };
        if (reciter == null) return null;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<QuranCatalogCubit>()..load(),
                child: ReciterScreen(reciterId: reciter.reciterId),
              ),
        );
      case Routes.quranHubPlayer:
        _logScreenView('QuranHubPlayerScreen');
        return MaterialPageRoute(
          // Named, so the mini player stands down over the full player.
          settings: settings,
          fullscreenDialog: true,
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<QuranCatalogCubit>()..load()),
                  // The text of the surah playing, loaded once it is shown.
                  BlocProvider(create: (_) => getIt<SurahReaderCubit>()),
                ],
                child: const ListenPlayerScreen(),
              ),
        );
      case Routes.quranHubSurah:
        _logScreenView('QuranHubSurahReaderScreen');
        final surah = switch (settings.arguments) {
          final SurahReaderArgs args => args,
          _ => const SurahReaderArgs(1),
        };
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<QuranCatalogCubit>()..load()),
                  BlocProvider(
                    create:
                        (_) =>
                            getIt<SurahReaderCubit>()..open(surah.surahNumber),
                  ),
                ],
                child: SurahReaderScreen(
                  surahNumber: surah.surahNumber,
                  startAyah: surah.startAyah,
                ),
              ),
        );
      case Routes.quranHubAyah:
        _logScreenView('QuranHubAyahStudyScreen');
        final ayah = switch (settings.arguments) {
          final AyahStudyArgs args => args,
          _ => null,
        };
        if (ayah == null) return null;
        return MaterialPageRoute(
          settings: settings,
          builder:
              (_) => BlocProvider(
                create:
                    (_) => getIt<AyahStudyCubit>()..open(ayah.surah, ayah.ayah),
                child: const AyahStudyScreen(),
              ),
        );
      case Routes.quranHubSearch:
        _logScreenView('QuranHubSearchScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<HubSearchCubit>(),
                child: const HubSearchScreen(),
              ),
        );
      case Routes.quranHubCollection:
        _logScreenView('QuranHubCollectionScreen');
        final collection = switch (settings.arguments) {
          final SurahCollectionArgs args => args,
          _ => null,
        };
        if (collection == null) return null;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<QuranCatalogCubit>()..load(),
                child: SurahCollectionScreen(
                  collectionId: collection.collectionId,
                ),
              ),
        );
      case Routes.quranHubJuz:
        _logScreenView('QuranHubJuzScreen');
        final juz = switch (settings.arguments) {
          final JuzArgs args => args.juz,
          _ => 1,
        };
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<JuzReaderCubit>()..open(juz),
                child: const JuzScreen(),
              ),
        );
      case Routes.quranHubPage:
        _logScreenView('QuranHubMushafPageScreen');
        final page = switch (settings.arguments) {
          final MushafPageArgs args => args.page,
          _ => 1,
        };
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<MushafPageCubit>()..open(page),
                child: const MushafPageScreen(),
              ),
        );
      case Routes.quranHubWords:
        _logScreenView('QuranHubWordsScreen');
        final wordsSurah = switch (settings.arguments) {
          final SurahStudyArgs args => args.surahNumber,
          _ => 1,
        };
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<QuranCatalogCubit>()..load()),
                  BlocProvider(
                    create: (_) => getIt<SurahWordsCubit>()..open(wordsSurah),
                  ),
                ],
                child: const SurahWordsScreen(),
              ),
        );
      case Routes.quranHubTafsir:
        _logScreenView('QuranHubTafsirScreen');
        final tafsir = switch (settings.arguments) {
          final SurahStudyArgs args => args,
          _ => const SurahStudyArgs(1),
        };
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<QuranCatalogCubit>()..load()),
                  BlocProvider(
                    create:
                        (_) => getIt<SurahTafsirReaderCubit>()..open(
                          tafsir.surahNumber,
                          sourceKey: tafsir.sourceKey,
                        ),
                  ),
                ],
                child: const HubSurahTafsirScreen(),
              ),
        );
      case Routes.quranHubMutashabihat:
        _logScreenView('QuranHubMutashabihatScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<QuranCatalogCubit>()..load()),
                  BlocProvider(
                    create: (_) => getIt<MutashabihatHomeCubit>()..load(),
                  ),
                ],
                child: const MutashabihatScreen(),
              ),
        );
      case Routes.quranHubSurahMutashabihat:
        _logScreenView('QuranHubSurahMutashabihatScreen');
        final similarSurah = switch (settings.arguments) {
          final SurahStudyArgs args => args.surahNumber,
          _ => 1,
        };
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (_) => getIt<SurahMutashabihatCubit>()..open(similarSurah),
                child: const SurahMutashabihatScreen(),
              ),
        );

      // ── UmmahAPI: tools hub and service status ───────────────────────────
      case Routes.islamicTools:
        _logScreenView('IslamicToolsScreen');
        return MaterialPageRoute(builder: (_) => const IslamicToolsScreen());
      case Routes.ummahApiStatus:
        _logScreenView('UmmahApiStatusScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<UmmahApiStatusCubit>()..load(),
                child: const UmmahApiStatusScreen(),
              ),
        );

      // ── UmmahAPI: hadith explorer ────────────────────────────────────────
      case Routes.hadithExplorer:
        _logScreenView('HadithExplorerHomeScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => getIt<HadithCollectionsCubit>()..load(),
                  ),
                  BlocProvider(create: (_) => getIt<RandomHadithCubit>()..load()),
                ],
                child: const HadithExplorerHomeScreen(),
              ),
        );
      case Routes.hadithExplorerCollection:
        _logScreenView('HadithCollectionScreen');
        final hadithCollection = switch (settings.arguments) {
          final HadithCollectionArgs args => args,
          _ => null,
        };
        if (hadithCollection == null) return null;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (_) =>
                        getIt<HadithCollectionCubit>()
                          ..load(hadithCollection.key),
                child: HadithCollectionScreen(args: hadithCollection),
              ),
        );
      case Routes.hadithExplorerDetail:
        _logScreenView('HadithExplorerDetailScreen');
        final explorerHadith = switch (settings.arguments) {
          final HadithDetailArgs args => args,
          _ => null,
        };
        if (explorerHadith == null) return null;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (_) => getIt<HadithDetailCubit>()..load(
                      explorerHadith.collection,
                      explorerHadith.number,
                      total: explorerHadith.totalHadiths,
                    ),
                child: HadithExplorerDetailScreen(args: explorerHadith),
              ),
        );
      case Routes.hadithExplorerSearch:
        _logScreenView('HadithSearchScreen');
        final hadithSearch = switch (settings.arguments) {
          final HadithSearchArgs args => args,
          _ => null,
        };
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (_) =>
                        getIt<HadithSearchCubit>()
                          ..selectCollection(hadithSearch?.collection),
                child: const HadithSearchScreen(),
              ),
        );

      // ── UmmahAPI: duas and the 99 names ──────────────────────────────────
      case Routes.duasHome:
        _logScreenView('DuasHomeScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<RandomDuaCubit>()..load()),
                  BlocProvider(
                    create: (_) => getIt<DuaCategoriesCubit>()..load(),
                  ),
                ],
                child: const DuasHomeScreen(),
              ),
        );
      case Routes.duasCategory:
        _logScreenView('DuaCategoryScreen');
        final duaCategory = switch (settings.arguments) {
          final DuaCategoryArgs args => args,
          _ => const DuaCategoryArgs.all(),
        };
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (_) => getIt<DuaListCubit>()..load(duaCategory.categoryId),
                child: DuaCategoryScreen(args: duaCategory),
              ),
        );
      case Routes.duasDetail:
        _logScreenView('DuaDetailScreen');
        final dua = switch (settings.arguments) {
          final DuaDetailArgs args => args,
          _ => null,
        };
        if (dua == null) return null;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<DuaDetailCubit>()..load(dua.duaId),
                child: const DuaDetailScreen(),
              ),
        );
      case Routes.duasSearch:
        _logScreenView('DuaSearchScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<DuaSearchCubit>(),
                child: const DuaSearchScreen(),
              ),
        );
      case Routes.asmaUlHusna:
        _logScreenView('AsmaUlHusnaHomeScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<AsmaHomeCubit>()..load()),
                  BlocProvider(create: (_) => getIt<AsmaRandomCubit>()..load()),
                  BlocProvider(create: (_) => getIt<AsmaDailyCubit>()..load()),
                  BlocProvider(create: (_) => getIt<AsmaSearchCubit>()),
                ],
                child: const AsmaUlHusnaHomeScreen(),
              ),
        );
      case Routes.asmaUlHusnaDetail:
        _logScreenView('AsmaNameDetailScreen');
        final asmaName = switch (settings.arguments) {
          final AsmaNameDetailArgs args => args,
          _ => null,
        };
        if (asmaName == null) return null;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (_) => getIt<AsmaNameDetailCubit>()..load(asmaName.number),
                child: AsmaNameDetailScreen(args: asmaName),
              ),
        );

      // ── UmmahAPI: Islamic names and zakat ────────────────────────────────
      case Routes.islamicNames:
        _logScreenView('IslamicNamesHomeScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(create: (_) => getIt<NamesListCubit>()..load()),
                  BlocProvider(create: (_) => getIt<RandomNameCubit>()..load()),
                  BlocProvider(create: (_) => getIt<NamesSearchCubit>()),
                ],
                child: const IslamicNamesHomeScreen(),
              ),
        );
      case Routes.islamicNameDetail:
        _logScreenView('NameDetailScreen');
        final nameArgs = switch (settings.arguments) {
          final NameDetailArgs args => args,
          _ => null,
        };
        if (nameArgs == null) return null;
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create:
                    (_) =>
                        getIt<NameDetailCubit>()
                          ..load(nameArgs.id, preview: nameArgs.preview),
                child: const NameDetailScreen(),
              ),
        );
      case Routes.zakat:
        _logScreenView('ZakatHomeScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<ZakatHomeCubit>()..load(),
                child: const ZakatHomeScreen(),
              ),
        );
      case Routes.zakatCalculator:
        _logScreenView('ZakatCalculatorScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<ZakatCalculatorCubit>()..load(),
                child: const ZakatCalculatorScreen(),
              ),
        );
      case Routes.zakatAgriculture:
        _logScreenView('AgricultureZakatScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<AgricultureZakatCubit>()..load(),
                child: const AgricultureZakatScreen(),
              ),
        );
      case Routes.zakatGuide:
        _logScreenView('ZakatGuideScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<ZakatGuideCubit>()..load(),
                child: const ZakatGuideScreen(),
              ),
        );

      // ── UmmahAPI: Islamic calendar and moon ──────────────────────────────
      case Routes.islamicCalendar:
        _logScreenView('IslamicCalendarHomeScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<IslamicCalendarHomeCubit>()..load(),
                child: const IslamicCalendarHomeScreen(),
              ),
        );
      case Routes.islamicCalendarConverter:
        _logScreenView('DateConverterScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<DateConverterCubit>()..load(),
                child: const DateConverterScreen(),
              ),
        );
      case Routes.islamicCalendarMonths:
        _logScreenView('HijriMonthsScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<HijriMonthsCubit>()..load(),
                child: const HijriMonthsScreen(),
              ),
        );
      case Routes.islamicCalendarEvents:
        _logScreenView('IslamicEventsScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<IslamicEventsCubit>()..load(),
                child: const IslamicEventsScreen(),
              ),
        );
      case Routes.islamicCalendarMoon:
        _logScreenView('MoonPhasesScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<MoonPhasesCubit>()..load(),
                child: const MoonPhasesScreen(),
              ),
        );

      // ── UmmahAPI: prayer timetable and qibla ─────────────────────────────
      case Routes.prayerTimetable:
        _logScreenView('PrayerTimetableHomeScreen');
        return MaterialPageRoute(
          builder:
              (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => getIt<PrayerTimetableHomeCubit>()..load(),
                  ),
                  BlocProvider(create: (_) => getIt<QiblaCubit>()..load()),
                ],
                child: const PrayerTimetableHomeScreen(),
              ),
        );
      case Routes.prayerTimetableMonth:
        _logScreenView('MonthlyTimetableScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<MonthlyTimetableCubit>()..load(),
                child: const MonthlyTimetableScreen(),
              ),
        );
      case Routes.prayerTimetableRamadan:
        _logScreenView('RamadanTimetableScreen');
        return MaterialPageRoute(
          builder:
              (_) => BlocProvider(
                create: (_) => getIt<RamadanTimetableCubit>()..load(),
                child: const RamadanTimetableScreen(),
              ),
        );

      default:
        return null;
    }
  }
}
