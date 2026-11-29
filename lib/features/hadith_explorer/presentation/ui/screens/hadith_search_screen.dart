import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../../logic/hadith_search/hadith_search_cubit.dart';
import '../hadith_explorer_routes.dart';
import '../models/hadith_detail_args.dart';
import '../widgets/hadith_collection_filter.dart';
import '../widgets/hadith_search_results.dart';

/// Searches the hadiths' English text, in all collections or one.
class HadithSearchScreen extends StatefulWidget {
  const HadithSearchScreen({super.key});

  @override
  State<HadithSearchScreen> createState() => _HadithSearchScreenState();
}

class _HadithSearchScreenState extends State<HadithSearchScreen> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HadithSearchCubit>();
    return UmmahScreen(
      title: 'البحث في الأحاديث',
      subtitle: 'في الترجمة الإنجليزية للكتب العشرة',
      headerBottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UmmahSearchField(
            controller: _query,
            hint: 'اكتب كلمة بالإنجليزية، مثل prayer',
            autofocus: true,
            textDirection: TextDirection.ltr,
            onChanged: cubit.queryChanged,
            onSubmitted: cubit.submit,
          ),
          SizedBox(height: 10.h),
          const _SearchCollectionFilter(),
        ],
      ),
      slivers: [HadithSearchResults(onOpen: _open)],
    );
  }

  void _open(UmmahHadith hadith) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushNamed(
      HadithExplorerRoutes.detail,
      arguments: HadithDetailArgs(
        collection: hadith.collection,
        number: hadith.number,
      ),
    );
  }
}

class _SearchCollectionFilter extends StatelessWidget {
  const _SearchCollectionFilter();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HadithSearchCubit, HadithSearchState, String?>(
      selector: (state) => state.collection,
      builder:
          (context, collection) => HadithCollectionFilter(
            selected: collection,
            padding: EdgeInsets.zero,
            onSelected: context.read<HadithSearchCubit>().selectCollection,
          ),
    );
  }
}
