import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/authentication/session/domain/repos/session_repo.dart';
import 'package:mishkat_almasabih/features/authentication/session/domain/usecases/is_signed_in_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/session/domain/usecases/sign_out_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/session/presentation/logic/session_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_azkar_catalog_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_favorite_azkar_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/data/repos/saved_books_repo_impl.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/repos/bookmark_repo.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/repos/saved_books_repo.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/get_bookmark_collections_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/get_cached_bookmark_collections_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/saved_books_use_cases.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/collections/get_collections_bookmark_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/saved_library/book_save_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/saved_library/saved_library_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/screens/bookmark_screen.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/save_book_button.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_bookmark.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_quran_bookmarks_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_surahs_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/remove_quran_bookmark_use_case.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/models/mushaf_reader_args.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_preferences_use_cases.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../azkar/azkar_fakes.dart';
import '../../quran/quran_fakes.dart';
import '../../quran_hub/quran_hub_fakes.dart';

class _GuestSession extends Fake implements SessionRepo {
  @override
  Future<bool> isSignedIn() async => false;
}

class _UnusedAccountBookmarks extends Fake implements BookmarkRepo {}

void main() {
  const book = SavedBook(slug: 'bukhari', title: 'صحيح البخاري');
  late SavedBooksRepoImpl books;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    books = SavedBooksRepoImpl();
    getIt.registerFactory(
      () => BookSaveCubit(
        GetSavedBooksUseCase(books),
        SetBookSavedUseCase(books),
      ),
    );
    final reading = FakeQuranReadingRepo(
      bookmarks: [
        QuranBookmark(
          page: 2,
          surahNumber: 2,
          surahName: 'البقرة',
          createdAt: DateTime(2026),
        ),
        QuranBookmark(
          page: 3,
          surahNumber: 2,
          surahName: 'البقرة',
          ayahId: 13,
          ayahNumber: 6,
          createdAt: DateTime(2026),
        ),
      ],
    );
    final azkar = FakeAzkarRepo()..favoriteIds = [sampleCatalog.first.id];
    getIt.registerFactory(
      () => SavedLibraryCubit(
        GetSavedBooksUseCase(books),
        SetBookSavedUseCase(books),
        GetQuranBookmarksUseCase(reading),
        RemoveQuranBookmarkUseCase(reading),
        GetListenPreferencesUseCase(
          FakeHubPreferencesRepo(
            listen: const ListenPreferences(favoriteSurahs: [2]),
          ),
        ),
        GetSurahsUseCase(FakeQuranRepo()),
        GetAzkarCatalogUseCase(azkar),
        GetFavoriteAzkarUseCase(azkar),
      ),
    );
  });

  tearDown(() => getIt.reset());

  testWidgets('guests can save books and see them in المحفوظات', (
    tester,
  ) async {
    final session = _GuestSession();
    final account = _UnusedAccountBookmarks();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider(
                  create:
                      (_) => SessionCubit(
                        IsSignedInUseCase(session),
                        SignOutUseCase(session),
                      ),
                ),
                BlocProvider(
                  create:
                      (_) => GetCollectionsBookmarkCubit(
                        GetCachedBookmarkCollectionsUseCase(account),
                        GetBookmarkCollectionsUseCase(account),
                      ),
                ),
              ],
              child: MaterialApp(
                home: Builder(
                  builder:
                      (context) => Scaffold(
                        body: Column(
                          children: [
                            const SaveBookButton(book: book),
                            TextButton(
                              onPressed:
                                  () => Navigator.pushNamed(
                                    context,
                                    Routes.bookmarkScreen,
                                  ),
                              child: const Text('فتح المحفوظات'),
                            ),
                          ],
                        ),
                      ),
                ),
                routes: {Routes.bookmarkScreen: (_) => const BookmarkScreen()},
              ),
            ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('حفظ الكتاب'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('إزالة الكتاب من المحفوظات'), findsOneWidget);

    await tester.tap(find.text('فتح المحفوظات'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterPill, 'الكتب'));
    await tester.pumpAndSettle();
    expect(find.text(book.title), findsOneWidget);

    await tester.tap(find.byTooltip('إزالة من المحفوظات'));
    await tester.pumpAndSettle();
    expect(find.text(book.title), findsNothing);
    expect(find.text('احفظ كتابًا من صفحة أبوابه.'), findsOneWidget);
  });

  testWidgets('saved ayahs are searchable and open at the exact location', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 720);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final session = _GuestSession();
    final account = _UnusedAccountBookmarks();
    MushafReaderArgs? opened;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider(
                  create:
                      (_) => SessionCubit(
                        IsSignedInUseCase(session),
                        SignOutUseCase(session),
                      ),
                ),
                BlocProvider(
                  create:
                      (_) => GetCollectionsBookmarkCubit(
                        GetCachedBookmarkCollectionsUseCase(account),
                        GetBookmarkCollectionsUseCase(account),
                      ),
                ),
              ],
              child: MaterialApp(
                home: const BookmarkScreen(),
                routes: {
                  Routes.mushafReader: (context) {
                    opened =
                        ModalRoute.of(context)!.settings.arguments
                            as MushafReaderArgs;
                    return const Scaffold();
                  },
                },
              ),
            ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterPill, 'المصحف'));
    await tester.pumpAndSettle();
    expect(find.textContaining('علامة صفحة'), findsOneWidget);
    expect(find.textContaining('علامة آية'), findsNothing);

    final search = find.byType(TextField);
    await tester.tap(find.widgetWithText(FilterPill, 'الكل'));
    await tester.enterText(search, '٦، البَقَرة');
    await tester.pumpAndSettle();
    expect(find.textContaining('علامة آية'), findsOneWidget);
    expect(find.textContaining('علامة صفحة'), findsNothing);

    await tester.tap(find.widgetWithText(FilterPill, 'المصحف'));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد نتائج مطابقة'), findsOneWidget);
    await tester.tap(find.text('مسح البحث'));
    await tester.pumpAndSettle();
    expect(find.textContaining('علامة صفحة'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterPill, 'الآيات'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('الآية ٦'));
    await tester.pumpAndSettle();

    expect(opened?.initialPage, 3);
    expect(opened?.surahNumber, 2);
    expect(opened?.highlightAyahId, 13);
  });
}
