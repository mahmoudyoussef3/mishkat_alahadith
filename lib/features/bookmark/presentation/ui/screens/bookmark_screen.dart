import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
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
                      const SliverToBoxAdapter(
                        child: ScreenTitleHeader(title: 'المحفوظات'),
                      ),
                      SliverToBoxAdapter(child: _filters()),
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

  Widget _filters() {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 8.h),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          for (final category in SavedCategory.values)
            FilterPill(
              label: category.label,
              selected: _selected == category,
              onTap: () {
                if (_selected == category) return;
                FocusManager.instance.primaryFocus?.unfocus();
                if (_scrollController.hasClients) _scrollController.jumpTo(0);
                setState(() => _selected = category);
              },
            ),
        ],
      ),
    );
  }

  List<Widget> _sections(BuildContext context) {
    final local = context.watch<SavedLibraryCubit>().state;
    final session = context.watch<SessionCubit>().state;
    final showHadith = _showAll || _selected == SavedCategory.hadith;
    final showChapters = _showAll || _selected == SavedCategory.chapters;
    final account =
        session is SessionSignedIn && (showHadith || showChapters)
            ? context.watch<GetBookmarksCubit>().state
            : null;
    final hadithCount =
        account is UserBookmarksSuccess ? account.hadithCount : null;
    final chapterCount =
        account is UserBookmarksSuccess ? account.chapterCount : null;
    final hasLocalItemsOrErrors =
        local != null &&
        [local.books, local.quran, local.surahs, local.azkar].any(
          (result) => result.when(
            success: (items) => items.isNotEmpty,
            failure: (_) => true,
          ),
        );

    return [
      if (showHadith || showChapters)
        ...switch (session) {
          SessionUnknown() => [const _LoadingSliver()],
          SessionSignedOut() => [
            if (!_showAll || (local != null && !hasLocalItemsOrErrors))
              const SliverToBoxAdapter(child: _SignInPrompt()),
          ],
          SessionSignedIn() => [
            if (!_showAll || hadithCount == null || hadithCount > 0)
              if (showHadith) ..._hadiths(hadithCount),
            if (showChapters && (!_showAll || (chapterCount ?? 0) > 0)) ...[
              if (_showAll)
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title:
                        '${SavedCategory.chapters.label} · ${toArabicDigits('$chapterCount')}',
                  ),
                ),
              const BookmarkList(
                selectedCollection: null,
                query: '',
                showHadiths: false,
              ),
            ],
          ],
        },
      if (_showAll || (!showHadith && !showChapters))
        if (local == null)
          const _LoadingSliver()
        else
          ...savedLibrarySections(context, local, _selected),
      if (_showAll &&
          session is SessionSignedIn &&
          hadithCount == 0 &&
          chapterCount == 0 &&
          local != null &&
          !hasLocalItemsOrErrors)
        SliverToBoxAdapter(
          child: StateMessage.empty(
            title: 'لا توجد محفوظات بعد',
            subtitle: 'اضغط على علامة الحفظ في المحتوى الذي تريد الرجوع إليه.',
          ),
        ),
    ];
  }

  List<Widget> _hadiths(int? count) => [
    if (_showAll && count != null && count > 0)
      SliverToBoxAdapter(
        child: SectionHeader(
          title: '${SavedCategory.hadith.label} · ${toArabicDigits('$count')}',
        ),
      ),
    if (!_showAll && (count ?? 0) > 0) ...[
      SliverToBoxAdapter(
        child: BookmarkCollectionsRow(
          selectedCollection: _collection,
          onCollectionSelected:
              (collection) => setState(() => _collection = collection),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 8.h),
          child: SearchBarWidget(
            hintText: 'ابحث في نص الحديث أو ملاحظاتك',
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value.trim()),
          ),
        ),
      ),
    ],
    BookmarkList(
      selectedCollection: _showAll ? null : _collection,
      query: _showAll ? '' : _query,
      showHadiths: true,
    ),
  ];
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
    subtitle: 'سجّل الدخول لعرض محفوظات حسابك ومجموعات الأحاديث.',
    actionLabel: 'تسجيل الدخول',
    actionIcon: Icons.login_rounded,
    onAction: () => Navigator.pushNamed(context, Routes.loginScreen),
  );
}
