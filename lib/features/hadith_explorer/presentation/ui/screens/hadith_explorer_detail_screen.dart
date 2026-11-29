import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';

import '../hadith_collection_labels.dart';
import '../models/hadith_detail_args.dart';
import '../widgets/hadith_detail_actions.dart';
import '../widgets/hadith_detail_body.dart';
import '../widgets/hadith_step_bar.dart';

/// One hadith in Arabic and English, stepped through by number.
class HadithExplorerDetailScreen extends StatelessWidget {
  const HadithExplorerDetailScreen({super.key, required this.args});

  final HadithDetailArgs args;

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: HadithCollectionLabels.shortName(args.collection),
      subtitle: 'بالعربية مع الترجمة الإنجليزية',
      actions: const [
        HadithDetailActionButton.copy(),
        HadithDetailActionButton.share(),
      ],
      headerBottom: const HadithStepBar(),
      slivers: const [HadithDetailBody()],
    );
  }
}
