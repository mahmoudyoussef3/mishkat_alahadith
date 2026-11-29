import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../domain/entities/hub_reading.dart';
import '../../logic/search/hub_search_cubit.dart';
import '../helpers/hub_navigation.dart';
import '../widgets/hub_visuals.dart';

/// Search across the translations and transliteration
/// (`GET /api/quran/search`), in one translation or all of them.
///
/// Expects [HubSearchCubit] from its route.
class HubSearchScreen extends StatefulWidget {
  const HubSearchScreen({super.key});

  @override
  State<HubSearchScreen> createState() => _HubSearchScreenState();
}

class _HubSearchScreenState extends State<HubSearchScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HubSearchCubit>();
    return UmmahScreen(
      title: 'البحث في معاني القرآن',
      subtitle: 'في الترجمات والنطق اللاتيني',
      headerBottom: Column(
        children: [
          UmmahSearchField(
            controller: _query,
            autofocus: true,
            hint: 'اكتب كلمة بالإنجليزية أو بلغة الترجمة… مثل mercy',
            onChanged: cubit.onQueryChanged,
            onSubmitted: cubit.submit,
          ),
          SizedBox(height: 10.h),
          const _TranslationFilter(),
        ],
      ),
      slivers: [
        BlocBuilder<HubSearchCubit, HubSearchState>(
          builder:
              (context, state) => switch (state) {
                HubSearchIdle() => const UmmahEmptySliver(
                  icon: Icons.travel_explore_rounded,
                  title: 'ابحث في معاني الآيات',
                  subtitle:
                      'تبحث هذه الخدمة في الترجمات الاثنتي عشرة وفي النطق اللاتيني. للبحث في النص العربي استخدم بحث المصحف.',
                ),
                HubSearchLoading() => const UmmahLoadingSliver(itemHeight: 130),
                HubSearchFailure(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: cubit.retry,
                ),
                HubSearchResultsState(:final hits) when hits.isEmpty =>
                  const UmmahEmptySliver(
                    title: 'لا توجد نتائج',
                    subtitle: 'جرّب كلمة أخرى أو ابحث في كل الترجمات',
                  ),
                HubSearchResultsState(:final hits, :final query) =>
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                    sliver: SliverList.builder(
                      itemCount: hits.length + 1,
                      itemBuilder:
                          (context, index) =>
                              index == 0
                                  ? _Count(count: hits.length)
                                  : _HitCard(
                                    hit: hits[index - 1],
                                    query: query,
                                  ),
                    ),
                  ),
              },
        ),
      ],
    );
  }
}

class _TranslationFilter extends StatelessWidget {
  const _TranslationFilter();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HubSearchCubit>();
    final selected = context.select<HubSearchCubit, QuranTranslation?>(
      (c) => c.state.translation,
    );
    return SizedBox(
      height: 36.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          FilterPill(
            label: 'كل الترجمات',
            selected: selected == null,
            onTap: () => cubit.setTranslation(null),
          ),
          for (final translation in QuranTranslation.values) ...[
            SizedBox(width: 6.w),
            FilterPill(
              label: translation.label,
              selected: selected == translation,
              onTap: () => cubit.setTranslation(translation),
            ),
          ],
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        '${toArabicDigits('$count')} نتيجة',
        style: TextStyles.labelLarge.copyWith(color: palette.secondaryText),
      ),
    );
  }
}

class _HitCard extends StatelessWidget {
  const _HitCard({required this.hit, required this.query});

  final HubSearchHit hit;
  final String query;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final rtl = QuranTranslation.tryKey(hit.translationSource)?.rtl ?? false;
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: UmmahCard(
        onTap: () => HubNavigation.openAyah(context, hit.surahNumber, hit.ayah),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                UmmahChip(label: hit.verseKey, icon: Icons.tag_rounded),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    '${hit.surahName} · ${ayahLabel(hit.ayah)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.labelLarge.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'فتح في السورة',
                  visualDensity: VisualDensity.compact,
                  onPressed:
                      () => HubNavigation.openReader(
                        context,
                        hit.surahNumber,
                        ayah: hit.ayah,
                      ),
                  icon: const Icon(Icons.open_in_new_rounded),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            QuranVerseText(text: hit.arabic, size: 21.sp),
            SizedBox(height: 8.h),
            _Highlighted(text: hit.translation, query: query, rtl: rtl),
            SizedBox(height: 4.h),
            LatinText(
              hit.translationSource,
              style: TextStyles.labelSmall.copyWith(color: palette.gray),
            ),
          ],
        ),
      ),
    );
  }
}

/// [text] with each case-insensitive occurrence of [query] in bold.
class _Highlighted extends StatelessWidget {
  const _Highlighted({required this.text, required this.query, required this.rtl});

  final String text;
  final String query;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final base = TextStyles.bodyMedium.copyWith(
      color: palette.primaryText,
      height: 1.6,
    );
    final mark = base.copyWith(
      fontWeight: FontWeight.w800,
      backgroundColor: palette.goldSoft,
      color: palette.goldInk,
    );
    final spans = <TextSpan>[];
    final lower = text.toLowerCase();
    final needle = query.toLowerCase();
    var cursor = 0;
    if (needle.isNotEmpty) {
      var found = lower.indexOf(needle);
      while (found >= 0) {
        if (found > cursor) spans.add(TextSpan(text: text.substring(cursor, found)));
        spans.add(
          TextSpan(text: text.substring(found, found + needle.length), style: mark),
        );
        cursor = found + needle.length;
        found = lower.indexOf(needle, cursor);
      }
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    return Text.rich(
      TextSpan(style: base, children: spans),
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      textAlign: rtl ? TextAlign.right : TextAlign.left,
    );
  }
}
