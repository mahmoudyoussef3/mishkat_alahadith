import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';

import '../../logic/hadith_collection/hadith_collection_cubit.dart';
import '../hadith_explorer_routes.dart';
import '../models/hadith_collection_args.dart';
import '../models/hadith_detail_args.dart';
import '../models/hadith_search_args.dart';
import '../widgets/hadith_collection_list.dart';
import '../widgets/jump_to_hadith_dialog.dart';

/// One collection's hadiths in order, read a page at a time.
class HadithCollectionScreen extends StatefulWidget {
  const HadithCollectionScreen({super.key, required this.args});

  final HadithCollectionArgs args;

  @override
  State<HadithCollectionScreen> createState() => _HadithCollectionScreenState();
}

class _HadithCollectionScreenState extends State<HadithCollectionScreen> {
  /// The next page is read once fewer pixels than this are left below.
  static const double _loadMoreExtent = 800;

  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.hasClients && _scroll.position.extentAfter < _loadMoreExtent) {
      context.read<HadithCollectionCubit>().loadMore();
    }
  }

  /// The collection's size: as read with its pages, else as passed in.
  int? get _total => switch (context.read<HadithCollectionCubit>().state) {
    HadithCollectionLoaded(:final total) => total,
    _ => widget.args.totalHadiths,
  };

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final total = args.totalHadiths;
    return UmmahScreen(
      title: args.arabicName,
      subtitle:
          total == null
              ? args.name
              : '${arabicCount(total, ArabicNoun.hadith)} · ${args.name}',
      controller: _scroll,
      onRefresh: context.read<HadithCollectionCubit>().refresh,
      actions: [
        AppIconButton(
          tooltip: 'الانتقال إلى حديث برقمه',
          icon: Icons.tag_rounded,
          onPressed: _jumpToNumber,
        ),
        AppIconButton(
          tooltip: 'البحث في هذا الكتاب',
          icon: Icons.search_rounded,
          onPressed:
              () => Navigator.of(context).pushNamed(
                HadithExplorerRoutes.search,
                arguments: HadithSearchArgs(collection: args.key),
              ),
        ),
      ],
      slivers: [
        HadithCollectionList(onOpen: (hadith) => _openNumber(hadith.number)),
      ],
    );
  }

  Future<void> _jumpToNumber() async {
    final number = await JumpToHadithDialog.show(context, total: _total);
    if (number == null || !mounted) return;
    _openNumber(number);
  }

  void _openNumber(String number) {
    Navigator.of(context).pushNamed(
      HadithExplorerRoutes.detail,
      arguments: HadithDetailArgs(
        collection: widget.args.key,
        number: number,
        totalHadiths: _total,
      ),
    );
  }
}
