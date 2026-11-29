import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_collection.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../../logic/hadith_collections/hadith_collections_cubit.dart';
import '../../logic/random_hadith/random_hadith_cubit.dart';
import '../hadith_explorer_routes.dart';
import '../models/hadith_collection_args.dart';
import '../models/hadith_detail_args.dart';
import '../widgets/hadith_collections_section.dart';
import '../widgets/hadith_explorer_stats.dart';
import '../widgets/hadith_search_pill.dart';
import '../widgets/random_hadith_hero.dart';

/// The hadith explorer's home: a random hadith, the ten collections, and
/// the way into the English search.
class HadithExplorerHomeScreen extends StatelessWidget {
  const HadithExplorerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'مستكشف الحديث',
      subtitle: 'عشرة كتب بالعربية مع الترجمة الإنجليزية',
      headerBottom: HadithSearchPill(
        onTap:
            () => Navigator.of(context).pushNamed(HadithExplorerRoutes.search),
      ),
      onRefresh:
          () async => Future.wait([
            context.read<HadithCollectionsCubit>().load(),
            context.read<RandomHadithCubit>().load(),
          ]),
      slivers: [
        const SliverToBoxAdapter(child: HadithExplorerStats()),
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'حديث عشوائي',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const RandomHadithFilter(),
                SizedBox(height: 12.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: RandomHadithHero(
                    onOpen: (hadith) => _openHadith(context, hadith),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: HadithCollectionsSection(
            onOpen: (collection) => _openCollection(context, collection),
          ),
        ),
      ],
    );
  }

  void _openHadith(BuildContext context, UmmahHadith hadith) {
    final collections = context.read<HadithCollectionsCubit>().state;
    final total = switch (collections) {
      HadithCollectionsLoaded(:final overview) =>
        overview.byKey(hadith.collection)?.totalHadiths,
      _ => null,
    };
    Navigator.of(context).pushNamed(
      HadithExplorerRoutes.detail,
      arguments: HadithDetailArgs(
        collection: hadith.collection,
        number: hadith.number,
        totalHadiths: total,
      ),
    );
  }

  void _openCollection(BuildContext context, HadithCollection collection) {
    Navigator.of(context).pushNamed(
      HadithExplorerRoutes.collection,
      arguments: HadithCollectionArgs(
        key: collection.key,
        name: collection.name,
        arabicName: collection.arabicName,
        totalHadiths: collection.totalHadiths,
      ),
    );
  }
}
