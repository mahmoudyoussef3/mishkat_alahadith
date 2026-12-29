import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mishkat_almasabih/features/about_us/presentation/ui/widgets/social_icons_row.dart';

void main() {
  testWidgets('social buttons show their Font Awesome icons in RTL', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder:
            (_, _) => const MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(body: SocialIconsRow()),
              ),
            ),
      ),
    );

    for (final icon in [
      FontAwesomeIcons.whatsapp,
      FontAwesomeIcons.instagram,
      FontAwesomeIcons.twitter,
      FontAwesomeIcons.facebook,
      FontAwesomeIcons.envelope,
    ]) {
      expect(find.byIcon(icon.data), findsOneWidget);
    }
  });
}
