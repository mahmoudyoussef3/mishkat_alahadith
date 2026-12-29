import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/detail_header.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/search_bar_widget.dart';
import 'package:mishkat_almasabih/features/search/search_history/domain/entities/search_history_entry.dart';
import 'package:mishkat_almasabih/features/search/search_history/presentation/logic/search_history_cubit.dart';
import 'package:shimmer/shimmer.dart';

/// Search: the query field, recent searches, and suggested topics for
/// people with no history yet.
class SearchWithFiltersScreen extends StatefulWidget {
  const SearchWithFiltersScreen({super.key});

  @override
  State<SearchWithFiltersScreen> createState() =>
      _SearchWithFiltersScreenState();
}

class _SearchWithFiltersScreenState extends State<SearchWithFiltersScreen> {
  static const _suggestions = [
    'الصبر',
    'بر الوالدين',
    'الصدقة',
    'صلاة الليل',
    'النية',
    'حسن الخلق',
  ];

  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    unawaited(
      context.read<SearchHistoryCubit>().addSearchItem(
        NewSearchHistoryEntry.forQuery(trimmed, DateTime.now()),
      ),
    );
    context.pushNamed(Routes.publicSearchSCreen, arguments: trimmed);
  }

  void _searchSuggestion(String query) {
    _controller.text = query;
    _search(query);
  }

  void _openHistoryEntry(SearchHistoryEntry entry) => context.pushNamed(
    Routes.filterResultSearch,
    arguments: {'search': entry.title},
  );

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
                title: 'البحث',
                bottom: Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: SearchBarWidget(
                    controller: _controller,
                    hintText: 'ابحث بكلمة أو بجزء من حديث',
                    onSearch: _search,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(bottom: 24.h),
                  children: [
                    BlocBuilder<SearchHistoryCubit, SearchHistoryState>(
                      builder:
                          (context, state) => switch (state) {
                            SearchHistorySuccess(:final historyItems)
                                when historyItems.isNotEmpty =>
                              _RecentSearches(
                                items: historyItems,
                                onOpen: _openHistoryEntry,
                                onRemove:
                                    (entry) => context
                                        .read<SearchHistoryCubit>()
                                        .deleteSearchItem(entry.id),
                                onClearAll:
                                    () =>
                                        context
                                            .read<SearchHistoryCubit>()
                                            .clearAllHistory(),
                              ),
                            SearchHistoryLoading() =>
                              const _RecentSearchesShimmer(),
                            _ => _Suggestions(
                              suggestions: _suggestions,
                              onSelected: _searchSuggestion,
                            ),
                          },
                    ),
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

class _RecentSearches extends StatelessWidget {
  const _RecentSearches({
    required this.items,
    required this.onOpen,
    required this.onRemove,
    required this.onClearAll,
  });

  final List<SearchHistoryEntry> items;
  final ValueChanged<SearchHistoryEntry> onOpen;
  final ValueChanged<SearchHistoryEntry> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'عمليات البحث الأخيرة',
                    style: TextStyles.titleLarge.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: onClearAll,
                child: Text(
                  'مسح الكل',
                  style: TextStyles.actionLabel.copyWith(
                    color: palette.purpleText,
                  ),
                ),
              ),
            ],
          ),
          for (var i = 0; i < items.length; i++)
            _RecentSearchRow(
              label: items[i].title,
              showDivider: i < items.length - 1,
              onTap: () => onOpen(items[i]),
              onRemove: () => onRemove(items[i]),
            ),
        ],
      ),
    );
  }
}

/// One past query: tap to search again, or remove it from the history.
class _RecentSearchRow extends StatelessWidget {
  const _RecentSearchRow({
    required this.label,
    required this.showDivider,
    required this.onTap,
    required this.onRemove,
  });

  final String label;
  final bool showDivider;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border:
            showDivider
                ? Border(bottom: BorderSide(color: palette.border))
                : null,
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 48.h),
          child: Row(
            children: [
              Icon(Icons.history_rounded, size: 20.r, color: palette.gray),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.bodyLarge.copyWith(
                    fontSize: 15.sp,
                    color: palette.primaryText,
                  ),
                ),
              ),
              Semantics(
                label: 'حذف "$label" من السجل',
                button: true,
                excludeSemantics: true,
                child: AppIconButton(
                  icon: Icons.close_rounded,
                  variant: AppIconButtonVariant.ghost,
                  onPressed: onRemove,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.suggestions, required this.onSelected});

  final List<String> suggestions;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const StateMessage(
          icon: Icons.manage_search_rounded,
          title: 'ابحث في آلاف الأحاديث',
          subtitle: 'اكتب كلمة أو جزءاً من حديث، أو جرّب أحد هذه المواضيع',
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final suggestion in suggestions)
                _QueryChip(
                  label: suggestion,
                  icon: Icons.north_west_rounded,
                  onTap: () => onSelected(suggestion),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QueryChip extends StatelessWidget {
  const _QueryChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Material(
      color: palette.cardBackground,
      shape: StadiumBorder(side: BorderSide(color: palette.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: AppSizes.chip.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16.r, color: palette.gray),
              SizedBox(width: 4.w),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 220.w),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.chipLabel.copyWith(
                    fontSize: 14.sp,
                    color: palette.secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentSearchesShimmer extends StatelessWidget {
  const _RecentSearchesShimmer();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 28.h, 16.w, 0),
      child: Shimmer.fromColors(
        baseColor: palette.shimmerBase,
        highlightColor: palette.shimmerHighlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final width in [180.0, 140.0, 200.0, 120.0])
              Padding(
                padding: EdgeInsets.symmetric(vertical: 17.h),
                child: Container(
                  width: width.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: palette.shimmerBase,
                    borderRadius: BorderRadius.circular(7.r),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
