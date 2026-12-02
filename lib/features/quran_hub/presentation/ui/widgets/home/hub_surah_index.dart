import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';

import '../../../../domain/entities/hub_catalog.dart';
import '../../../../domain/services/surah_filter.dart';
import '../../../logic/catalog/quran_hub_cubits.dart';
import '../../helpers/hub_navigation.dart';
import '../hub_surah_tile.dart';

/// Every surah, filtered as the listener types its name (Arabic or
/// English) or number. Tapping one plays it, Quranify-style.
class HubSurahIndex extends StatefulWidget {
  const HubSurahIndex({super.key, required this.catalog});

  final QuranCatalog catalog;

  @override
  State<HubSurahIndex> createState() => _HubSurahIndexState();
}

class _HubSurahIndexState extends State<HubSurahIndex> {
  final _query = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<HubSurah> get _surahs => filterSurahs(widget.catalog.surahs, _filter);

  @override
  Widget build(BuildContext context) {
    final surahs = _surahs;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: UmmahSection(
            title:
                'السور (${toArabicDigits('${widget.catalog.surahs.length}')})',
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: UmmahSearchField(
                controller: _query,
                hint: 'ابحث باسم السورة أو رقمها',
                onChanged: (value) => setState(() => _filter = value),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 10.h)),
        if (surahs.isEmpty)
          const UmmahEmptySliver(title: 'لا توجد سورة بهذا الاسم')
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            sliver: SliverList.builder(
              itemCount: surahs.length,
              itemBuilder: (context, index) {
                final surah = surahs[index];
                return HubSurahTile(
                  surah: surah,
                  onTap:
                      () => HubNavigation.play(
                        context,
                        widget.catalog,
                        surah.number,
                      ),
                  onAction:
                      (action) => HubNavigation.onSurahAction(
                        context,
                        widget.catalog,
                        surah,
                        action,
                      ),
                );
              },
            ),
          ),
      ],
    );
  }
}
