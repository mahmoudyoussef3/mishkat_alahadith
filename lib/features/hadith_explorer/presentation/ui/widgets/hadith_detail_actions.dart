import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/deep_links/hadith_link.dart';
import 'package:mishkat_almasabih/core/helpers/functions.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import '../../logic/hadith_detail/hadith_detail_cubit.dart';
import '../hadith_share_text.dart';

/// Copies the hadith shown, or shares the link that opens it; disabled until
/// it is read.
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
            tooltip: _share ? 'مشاركة رابط الحديث' : 'نسخ الحديث',
            icon: _share ? Icons.ios_share_rounded : Icons.copy_rounded,
            onPressed: hadith == null ? null : _action(context, hadith),
          ),
    );
  }

  VoidCallback? _action(BuildContext context, UmmahHadith hadith) {
    if (!_share) {
      return () => UmmahShare.copy(context, hadithShareText(hadith));
    }
    final link = HadithLink.buildCollection(
      collection: hadith.collection,
      number: hadith.number,
    );
    return link == null ? null : () => shareHadithLink(context, link);
  }
}
