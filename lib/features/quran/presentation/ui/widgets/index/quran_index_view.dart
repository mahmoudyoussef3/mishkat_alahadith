import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/snackbars.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_bookmark.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_hizb_quarter.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_juz.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/recitation.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/hizb_index/quran_hizb_index_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_index/quran_index_cubit.dart';
import 'package:mushaf_text/mushaf_text.dart' show toArabicNumerals;

import 'hizb_quarter_tile.dart';
import 'juz_tile.dart';
import 'quran_bookmark_tile.dart';
import 'quran_index_row.dart';
import 'surah_filter_field.dart';
import 'surah_tile.dart';

enum QuranIndexTab {
  surahs('السور'),
  juz('الأجزاء'),
  hizbs('الأحزاب'),
  bookmarks('العلامات');

  const QuranIndexTab(this.label);

  final String label;
}

typedef OpenQuranPage =
    void Function(int page, {int? ayahId, int? surahNumber});

/// Recites [request], turning to [page] to follow it.
typedef ListenToQuran =
    void Function(
      RecitationRequest request, {
      required int page,
      int? surahNumber,
    });

/// The surah, juz and hizb indexes and the bookmarks behind one switch.
///
/// Used full-screen on the Quran home and inside a sheet over the mushaf, so
/// it takes an optional scroll controller and any slivers to show above the
/// switch. Its colours come from the palette around it.
class QuranIndexView extends StatefulWidget {
  final OpenQuranPage onOpenPage;

  /// Offers to listen to each surah, juz and quarter; no listen buttons
  /// without it.
  final ListenToQuran? onListen;
  final ScrollController? controller;
  final List<Widget> leadingSlivers;

  /// Marks the surah and juz being read, when shown over the mushaf.
  final int? currentPage;

  const QuranIndexView({
    super.key,
    required this.onOpenPage,
    this.onListen,
    this.controller,
    this.leadingSlivers = const [],
    this.currentPage,
  });

  @override
  State<QuranIndexView> createState() => _QuranIndexViewState();
}

class _QuranIndexViewState extends State<QuranIndexView> {
  QuranIndexTab _tab = QuranIndexTab.surahs;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: widget.controller,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        ...widget.leadingSlivers,
        SliverPadding(
          padding: EdgeInsetsDirectional.fromSTEB(20.w, 20.h, 20.w, 12.h),
          sliver: SliverToBoxAdapter(
            child: _QuranIndexTabs(selected: _tab, onChanged: _selectTab),
          ),
        ),
        if (_tab == QuranIndexTab.surahs)
          SliverPadding(
            padding: EdgeInsetsDirectional.fromSTEB(20.w, 0, 20.w, 20.h),
            sliver: const SliverToBoxAdapter(child: SurahFilterField()),
          ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          sliver: BlocBuilder<QuranIndexCubit, QuranIndexState>(
            builder:
                (context, state) => switch (state) {
                  QuranIndexLoading() => const QuranIndexShimmer(),
                  QuranIndexFailure(:final message) => SliverToBoxAdapter(
                    child: StateMessage.error(
                      message: message,
                      onRetry: context.read<QuranIndexCubit>().load,
                    ),
                  ),
                  QuranIndexLoaded() => switch (_tab) {
                    QuranIndexTab.surahs => _SurahList(
                      state: state,
                      currentPage: widget.currentPage,
                      onOpenPage: widget.onOpenPage,
                      onListen: widget.onListen,
                    ),
                    QuranIndexTab.juz => _JuzList(
                      juzList: state.juzList,
                      currentPage: widget.currentPage,
                      onOpenPage: widget.onOpenPage,
                      onListen: widget.onListen,
                    ),
                    QuranIndexTab.hizbs => _HizbList(
                      currentPage: widget.currentPage,
                      onOpenPage: widget.onOpenPage,
                      onListen: widget.onListen,
                    ),
                    QuranIndexTab.bookmarks => _BookmarkList(
                      bookmarks: state.bookmarks,
                      onOpenPage: widget.onOpenPage,
                    ),
                  },
                },
          ),
        ),
        SliverSafeArea(
          top: false,
          sliver: SliverToBoxAdapter(child: SizedBox(height: 28.h)),
        ),
      ],
    );
  }

  /// The hizb index comes from the network the first time, so it is only
  /// fetched once asked for.
  void _selectTab(QuranIndexTab tab) {
    if (tab == _tab) return;
    FocusScope.of(context).unfocus();
    setState(() => _tab = tab);
    if (tab == QuranIndexTab.hizbs) {
      context.read<QuranHizbIndexCubit>().loadIfNeeded();
    }
  }
}

class _QuranIndexTabs extends StatelessWidget {
  const _QuranIndexTabs({required this.selected, required this.onChanged});

  final QuranIndexTab selected;
  final ValueChanged<QuranIndexTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    // Nested radius: the 14 track less its 4 padding.
    final radius = BorderRadius.circular((AppRadius.md - 4).r);

    return Material(
      color: palette.lightGray,
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      child: Padding(
        padding: EdgeInsets.all(4.r),
        child: Row(
          children: [
            for (final tab in QuranIndexTab.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: tab == selected,
                  child: Ink(
                    decoration: BoxDecoration(
                      color: tab == selected ? palette.primarySoft : null,
                      borderRadius: radius,
                    ),
                    child: InkWell(
                      borderRadius: radius,
                      onTap: () => onChanged(tab),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 8.h,
                          ),
                          child: Center(
                            child: Text(
                              tab.label,
                              textAlign: TextAlign.center,
                              style: TextStyles.chipLabel.copyWith(
                                color:
                                    tab == selected
                                        ? palette.purpleText
                                        : palette.secondaryText,
                                fontWeight:
                                    tab == selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SurahList extends StatelessWidget {
  final QuranIndexLoaded state;
  final int? currentPage;
  final OpenQuranPage onOpenPage;
  final ListenToQuran? onListen;

  const _SurahList({
    required this.state,
    required this.currentPage,
    required this.onOpenPage,
    required this.onListen,
  });

  @override
  Widget build(BuildContext context) {
    final surahs = state.visibleSurahs;
    if (surahs.isEmpty) {
      return SliverToBoxAdapter(
        child: StateMessage(
          icon: Icons.search_off_rounded,
          title: 'لا توجد سورة مطابقة',
          subtitle: 'لا توجد سورة تطابق «${state.query.trim()}»',
        ),
      );
    }
    final page = currentPage;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: QuranIndexHeader(
            title: state.query.trim().isEmpty ? 'السور' : 'نتائج البحث',
            shown: toArabicNumerals(surahs.length),
            total: toArabicNumerals(state.surahs.length),
          ),
        ),
        QuranIndexCard(
          sliver: SliverList.builder(
            itemCount: surahs.length,
            itemBuilder: (context, i) {
              final surah = surahs[i];
              return SurahTile(
                surah: surah,
                isFirst: i == 0,
                isLast: i == surahs.length - 1,
                isCurrent: page != null && surah.containsPage(page),
                onTap:
                    () =>
                        onOpenPage(surah.startPage, surahNumber: surah.number),
                onListen: switch (onListen) {
                  final listen? =>
                    () => listen(
                      RecitationOfScope(RecitationScope.surah(surah.number)),
                      page: surah.startPage,
                      surahNumber: surah.number,
                    ),
                  null => null,
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _JuzList extends StatelessWidget {
  final List<QuranJuz> juzList;
  final int? currentPage;
  final OpenQuranPage onOpenPage;
  final ListenToQuran? onListen;

  const _JuzList({
    required this.juzList,
    required this.currentPage,
    required this.onOpenPage,
    required this.onListen,
  });

  @override
  Widget build(BuildContext context) {
    final page = currentPage;
    final current =
        page == null ? null : QuranJuz.containingPage(juzList, page);
    final total = toArabicNumerals(juzList.length);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: QuranIndexHeader(title: 'الأجزاء', shown: total, total: total),
        ),
        QuranIndexCard(
          sliver: SliverList.builder(
            itemCount: juzList.length,
            itemBuilder: (context, i) {
              final juz = juzList[i];
              return JuzTile(
                juz: juz,
                isFirst: i == 0,
                isLast: i == juzList.length - 1,
                isCurrent: juz.number == current?.number,
                onTap: () => onOpenPage(juz.startPage),
                onListen: switch (onListen) {
                  final listen? =>
                    () => listen(
                      RecitationOfScope(RecitationScope.juz(juz.number)),
                      page: juz.startPage,
                      surahNumber: juz.startSurahNumber,
                    ),
                  null => null,
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HizbList extends StatelessWidget {
  final int? currentPage;
  final OpenQuranPage onOpenPage;
  final ListenToQuran? onListen;

  const _HizbList({
    required this.currentPage,
    required this.onOpenPage,
    required this.onListen,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranHizbIndexCubit, QuranHizbIndexState>(
      builder:
          (context, state) => switch (state) {
            QuranHizbIndexIdle() ||
            QuranHizbIndexLoading() => const QuranIndexShimmer(),
            QuranHizbIndexFailure(:final message) => SliverToBoxAdapter(
              child: StateMessage.error(
                message: message,
                onRetry: context.read<QuranHizbIndexCubit>().load,
              ),
            ),
            QuranHizbIndexLoaded(:final quarters) => _quarters(quarters),
          },
    );
  }

  Widget _quarters(List<QuranHizbQuarter> quarters) {
    final page = currentPage;
    // The last quarter to begin by the current page is the one being read.
    final current =
        page == null
            ? null
            : quarters.where((q) => q.page <= page).lastOrNull?.number;
    final total = toArabicNumerals(quarters.length);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: QuranIndexHeader(
            title: 'أرباع الأحزاب',
            shown: total,
            total: total,
          ),
        ),
        QuranIndexCard(
          sliver: SliverList.builder(
            itemCount: quarters.length,
            itemBuilder: (context, i) {
              final quarter = quarters[i];
              return HizbQuarterTile(
                quarter: quarter,
                isFirst: i == 0,
                isLast: i == quarters.length - 1,
                isCurrent: quarter.number == current,
                onTap:
                    () => onOpenPage(
                      quarter.page,
                      ayahId: quarter.startAyahId,
                      surahNumber: quarter.surahNumber,
                    ),
                onListen: switch (onListen) {
                  final listen? =>
                    () => listen(
                      RecitationOfScope(
                        RecitationScope.hizbQuarter(quarter.number),
                      ),
                      page: quarter.page,
                      surahNumber: quarter.surahNumber,
                    ),
                  null => null,
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BookmarkList extends StatelessWidget {
  final List<QuranBookmark>? bookmarks;
  final OpenQuranPage onOpenPage;

  const _BookmarkList({required this.bookmarks, required this.onOpenPage});

  @override
  Widget build(BuildContext context) {
    final bookmarks = this.bookmarks;
    if (bookmarks == null) {
      return SliverToBoxAdapter(
        child: StateMessage.error(
          message: 'تعذر تحميل العلامات المحفوظة',
          onRetry: context.read<QuranIndexCubit>().refreshReadingData,
        ),
      );
    }
    if (bookmarks.isEmpty) {
      return const SliverToBoxAdapter(
        child: StateMessage(
          icon: Icons.bookmark_add_outlined,
          title: 'لا توجد علامات بعد',
          subtitle:
              'احفظ صفحتك من شريط القراءة، أو آية بالضغط عليها في المصحف.',
        ),
      );
    }
    final total = toArabicNumerals(bookmarks.length);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: QuranIndexHeader(
            title: 'العلامات المحفوظة',
            shown: total,
            total: total,
          ),
        ),
        QuranIndexCard(
          sliver: SliverList.builder(
            itemCount: bookmarks.length,
            itemBuilder: (context, i) {
              final bookmark = bookmarks[i];
              return QuranBookmarkTile(
                bookmark: bookmark,
                isFirst: i == 0,
                isLast: i == bookmarks.length - 1,
                onTap:
                    () => onOpenPage(
                      bookmark.page,
                      ayahId: bookmark.ayahId,
                      surahNumber: bookmark.surahNumber,
                    ),
                onDelete: () => _delete(context, bookmark),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, QuranBookmark bookmark) async {
    final removed = await context.read<QuranIndexCubit>().removeBookmark(
      bookmark,
    );
    if (!removed && context.mounted) {
      showErrorSnackbar(context, 'تعذر حذف العلامة، حاول مرة أخرى');
    }
  }
}
