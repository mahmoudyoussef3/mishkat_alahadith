import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/hub_visuals.dart';

import '../quran_hub_fakes.dart';

void main() {
  testWidgets('all reciters show a local monogram in RTL', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, _) => const MaterialApp(
              home: Scaffold(
                body: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    children: [
                      ReciterAvatar(reciter: alafasy, size: 64),
                      ReciterAvatar(reciter: sudais, size: 64),
                    ],
                  ),
                ),
              ),
            ),
      ),
    );

    expect(find.text('م'), findsOneWidget);
    expect(find.text('ع'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });
}
