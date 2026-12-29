import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mishkat_almasabih/core/deep_links/hadith_link.dart';
import 'package:mishkat_almasabih/core/notification/firebase_service/notification_handler.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/ui/models/hadith_detail_args.dart';

class DeepLinkRouter {
  static Future<void> handle(Uri uri) async {
    final target = HadithLink.parse(uri);

    if (target == null) {
      if (kDebugMode) debugPrint('❌ Unhandled deep link: $uri');
      return;
    }

    await _waitForNavigator();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;
      switch (target) {
        case ExplainedHadithLink(:final id):
          navigator.pushNamed(Routes.shareHadithLink, arguments: id);
        case BookHadithLink():
          navigator.pushNamed(Routes.shareBookHadithLink, arguments: target);
        // The screen loads the hadith itself. Opened over the splash, the
        // splash puts Home beneath it.
        case CollectionHadithLink(:final collection, :final number):
          navigator.pushNamed(
            Routes.hadithExplorerDetail,
            arguments: HadithDetailArgs(collection: collection, number: number),
          );
      }
    });
  }

  static Future<void> _waitForNavigator() async {
    const maxWait = Duration(seconds: 5);
    const step = Duration(milliseconds: 50);

    final start = DateTime.now();

    while (navigatorKey.currentState == null) {
      if (DateTime.now().difference(start) > maxWait) return;
      await Future.delayed(step);
    }

    await Future.delayed(const Duration(milliseconds: 50));
  }
}
