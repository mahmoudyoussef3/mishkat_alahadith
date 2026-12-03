import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/entities/user_bookmark.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/saved_search.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/core/widgets/screen_title_header.dart';
import 'package:mishkat_almasabih/core/widgets/search_bar_widget.dart';
import 'package:mishkat_almasabih/core/widgets/section_header.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/authentication/session/presentation/logic/session_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/collections/get_collections_bookmark_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/get_bookmarks/user_bookmarks_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/saved_library/saved_library_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/book_collections_row.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/bookmark_list.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/ui/widgets/saved_library_sections.dart';
import 'package:mishkat_almasabih/features/main_navigation/presentation/logic/main_navigation_cubit.dart';

class BookmarkScreen extends StatelessWidget {
  const BookmarkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SavedLibraryCubit>()..load(),
      child: const _BookmarkView(),
    );
  }
}

class _BookmarkView extends StatefulWidget {
  const _BookmarkView();

  @override
  State<_BookmarkView> createState() => _BookmarkViewState();
}

class _BookmarkViewState extends State<_BookmarkView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  SavedCategory _selected = SavedCategory.all;
  String? _collection;
  String _query = '';
  bool? _routeWasCurrent;

  bool get _showAll => _selected == SavedCategory.all;

  @override
  void initState() {
    super.initState();
    context.read<SessionCubit>().checkSession();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.isCurrentOf(context);
    final returned = isCurrent == true && _routeWasCurrent == false;
    _routeWasCurrent = isCurrent;
    if (returned) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final navigation = context.read<MainNavigationCubit?>();
        if (navigation == null || navigation.state == MainTab.saved) _refresh();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await Future.wait([
      context.read<SavedLibraryCubit>().load(),
      if (context.read<SessionCubit>().isSignedIn) ...[
        context.read<GetBookmarksCubit>().getUserBookmarks(),
        context.read<GetCollectionsBookmarkCubit>().getBookMarkCollections(),
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final navigation = context.read<MainNavigationCubit?>();
    final page =
        BlocListener<GetCollectionsBookmarkCubit, GetCollectionsBookmarkState>(
          listener: (_, state) {
            if (_collection != null &&
                state is GetCollectionsBookmarkSuccess &&
                !state.collections.any(
                  (collection) => collection.collection == _collection,
                )) {
              setState(() => _collection = null);
            }
          },
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: ColorsManager.secondaryBackground,
              body: SafeArea(
                bottom: !EmbeddedScreenScope.isEmbedded(context),
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverToBoxAdapter(child: _toolbar(context)),
                      ..._sections(context),
                      SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
    if (navigation == null) return page;
    return BlocListener<MainNavigationCubit, MainTab>(
      bloc: navigation,
      listenWhen: (_, tab) => tab == MainTab.saved,
      listener: (context, _) => context.read<SavedLibraryCubit>().load(),
      child: page,
    );
  }

  void _selectCategory(SavedCategory category) {
    if (_selected == category) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    setState(() => _selected = category);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Widget _toolbar(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 8.h, 12.w, 4.h),
      child: DecoratedBox(
        decoration: AppSurfaces.card(palette),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenTitleHeader(
              title: 'المحفوظات',
              trailing: Icon(
                Icons.bookmarks_outlined,
                color: palette.purpleText,
                size: 26.r,
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 14.w, 12.h),
              child: SearchBarWidget(
                hintText: 'ابحث في المحفوظات',
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(14.w, 0, 14.w, 14.h),
              child: Wrap(
                spacing: 6.w,
                runSpacing: 6.h,
                children: [
                  for (final category in SavedCategory.values)
                    IntrinsicWidth(
                      child: FilterPill(
                        label: category.label,
                        selected: _selected == category,
                        onTap: () => _selectCategory(category),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _sections(BuildContext context) {
    final search = SavedSearch(_query);
    final library = context.watch<SavedLibraryCubit>().state;
    final local = library == null ? null : search.filterLibrary(library);
    final session = context.watch<SessionCubit>().state;
    final showHadith = _showAll || _selected == SavedCategory.hadith;
    final showChapters = _showAll || _selected == SavedCategory.chapters;
    final account =
        session is SessionSignedIn && (showHadith || showChapters)
            ? context.watch<GetBookmarksCubit>().state
            : null;

    final hadiths = <UserBookmark>[];
    final chapters = <UserBookmark>[];
    if (account is UserBookmarksSuccess) {
      for (final bookmark in account.bookmarks) {
        switch (bookmark.type) {
          case 'hadith'
              when showHadith &&
                  (_showAll ||
                      _collection == null ||
                      bookmark.collection == _collection):
            if (search.matchesBookmark(bookmark)) hadiths.add(bookmark);
          case 'chapter' when showChapters:
            if (search.matchesBookmark(bookmark)) chapters.add(bookmark);
        }
      }
    }

    final hasLocalItemsOrErrors =
        local != null &&
        [local.books, local.quran, local.surahs, local.azkar].any(
          (result) => result.when(
            success: (items) => items.isNotEmpty,
            failure: (_) => true,
          ),
        );
    final showEmptyOverview =
        _showAll &&
        (account is UserBookmarksSuccess ||
            (session is SessionSignedOut && search.isActive)) &&
        hadiths.isEmpty &&
        chapters.isEmpty &&
        local != null &&
        !hasLocalItemsOrErrors;

    return [
      if (showHadith || showChapters)
        ...switch (session) {
          SessionUnknown() => [const _LoadingSliver()],
          SessionSignedOut() => [
            if (!_showAll ||
                (!search.isActive && local != null && !hasLocalItemsOrErrors))
              const SliverToBoxAdapter(child: _SignInPrompt()),
          ],
          SessionSignedIn() => switch (account) {
            GetBookmarksFailure(:final message) => [
              SliverToBoxAdapter(
                child: StateMessage.error(
                  message: message,
                  onRetry: context.read<GetBookmarksCubit>().getUserBookmarks,
                ),
              ),
            ],
            UserBookmarksSuccess() => [
              if (_selected == SavedCategory.hadith && account.hadithCount > 0)
                SliverToBoxAdapter(
                  child: BookmarkCollectionsRow(
                    selectedCollection: _collection,
                    onCollectionSelected:
                        (collection) =>
                            setState(() => _collection = collection),
                  ),
                ),
              if (showHadith)
                ..._accountSection(
                  SavedCategory.hadith,
                  hadiths,
                  search.isActive,
                ),
              if (showChapters)
                ..._accountSection(
                  SavedCategory.chapters,
                  chapters,
                  search.isActive,
                ),
            ],
            _ => [const _LoadingSliver()],
          },
        },
      if (_showAll || (!showHadith && !showChapters))
        if (local == null)
          const _LoadingSliver()
        else
          ...savedLibrarySections(
            context,
            local,
            _selected,
            searching: search.isActive,
            onClear: _clearSearch,
            onSelect: _selectCategory,
          ),
      if (showEmptyOverview)
        SliverToBoxAdapter(
          child:
              search.isActive
                  ? _noResults()
                  : StateMessage.empty(
                    title: 'لا توجد محفوظات بعد',
                    subtitle:
                        'اضغط على علامة الحفظ في المحتوى الذي تريد الرجوع إليه.',
                  ),
        ),
    ];
  }

  Widget _noResults() => StateMessage(
    icon: Icons.search_off_rounded,
    title: 'لا توجد نتائج مطابقة',
    actionLabel: 'مسح البحث',
    onAction: _clearSearch,
  );

  List<Widget> _accountSection(
    SavedCategory category,
    List<UserBookmark> bookmarks,
    bool searching,
  ) {
    final isHadith = category == SavedCategory.hadith;
    if (bookmarks.isEmpty) {
      if (_showAll) return [];
      return [
        SliverToBoxAdapter(
          child:
              searching
                  ? _noResults()
                  : StateMessage.empty(
                    title: switch (category) {
                      SavedCategory.hadith when _collection != null =>
                        'لا توجد أحاديث في هذه المجموعة',
                      SavedCategory.hadith => 'لم تحفظ أي حديث بعد',
                      _ => 'لم تحفظ أي باب بعد',
                    },
                    subtitle:
                        isHadith
                            ? null
                            : 'احفظ الأبواب من صفحة الباب للرجوع إليها بسرعة',
                    actionLabel:
                        isHadith && _collection != null
                            ? 'عرض كل المجموعات'
                            : null,
                    onAction: () => setState(() => _collection = null),
                  ),
        ),
      ];
    }
    return [
      SliverToBoxAdapter(
        child: SectionHeader(
          title: '${category.label} · ${toArabicDigits('${bookmarks.length}')}',
          actionLabel: _showAll && bookmarks.length > 2 ? 'عرض الكل' : null,
          onAction: () {
            if (isHadith) _collection = null;
            _selectCategory(category);
          },
        ),
      ),
      BookmarkList(
        bookmarks: _showAll ? bookmarks.take(2).toList() : bookmarks,
        showHadiths: isHadith,
      ),
    ];
  }
}

class _LoadingSliver extends StatelessWidget {
  const _LoadingSliver();

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 24.h),
      child: Center(
        child: SizedBox.square(
          dimension: 28.r,
          child: const CircularProgressIndicator(strokeWidth: 2.5),
        ),
      ),
    ),
  );
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt();

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.bookmark_border_rounded,
    title: 'الأحاديث والأبواب المحفوظة',
    tone: StateTone.primary,
    subtitle: 'سجّل الدخول لعرض محفوظات حسابك ومجموعات الأحاديث.',
    actionLabel: 'تسجيل الدخول',
    actionIcon: Icons.login_rounded,
    onAction: () => Navigator.pushNamed(context, Routes.loginScreen),
  );
}
