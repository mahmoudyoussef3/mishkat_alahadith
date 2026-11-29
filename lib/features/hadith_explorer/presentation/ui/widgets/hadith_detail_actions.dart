import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../../logic/hadith_detail/hadith_detail_cubit.dart';
import '../hadith_collection_labels.dart';
import '../hadith_share_text.dart';

/// Copies or shares the hadith shown; disabled until it is read.
class HadithDetailActionButton extends StatelessWidget {
  const HadithDetailActionButton.copy({super.key}) : _share = false;

  const HadithDetailActionButton.share({super.key}) : _share = true;

  final bool _share;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HadithDetailCubit, HadithDetailState, UmmahHadith?>(
      selector:
          (state) => switch (state) {
            HadithDetailLoaded(:final hadith) => hadith,
            _ => null,
          },
      builder:
          (context, hadith) => AppIconButton(
            tooltip: _share ? 'مشاركة الحديث' : 'نسخ الحديث',
            icon: _share ? Icons.ios_share_rounded : Icons.copy_rounded,
            onPressed: hadith == null ? null : () => _act(context, hadith),
          ),
    );
  }

  void _act(BuildContext context, UmmahHadith hadith) {
    final text = hadithShareText(hadith);
    if (_share) {
      final source = HadithCollectionLabels.shortName(
        hadith.collection,
        fallback: hadith.collectionName,
      );
      UmmahShare.share(text, subject: 'حديث من $source');
    } else {
      UmmahShare.copy(context, text);
    }
  }
}
