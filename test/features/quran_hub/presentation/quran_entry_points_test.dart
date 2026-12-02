import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_quran_section.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/catalog/quran_hub_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/listen_player_screen.dart';

import '../quran_hub_fakes.dart';

Widget _host(Widget child, Map<String, WidgetBuilder> routes) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder:
      (_, _) => MaterialApp(
        routes: routes,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: child),
        ),
      ),
);

void main() {
  testWidgets('the home Mushaf tile opens the main Quran route', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const HomeQuranSection(), {
        Routes.quranScreen: (_) => const Scaffold(body: Text('Quran hub')),
      }),
    );

    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();

    expect(find.text('Quran hub'), findsOneWidget);
  });

  testWidgets('the idle player opens the reciter catalog', (tester) async {
    final listen = listenCubit();
    addTearDown(listen.close);
    final repo = FakeQuranHubRepo();
    final catalog = QuranCatalogCubit(
      GetHubSurahsUseCase(repo),
      GetHubRecitersUseCase(repo),
      GetQuranLibraryInfoUseCase(repo),
    );
    addTearDown(catalog.close);

    await tester.pumpWidget(
      _host(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: listen),
            BlocProvider.value(value: catalog),
          ],
          child: const ListenPlayerScreen(),
        ),
        {
          Routes.quranHubReciters:
              (_) => const Scaffold(body: Text('Reciter catalog')),
        },
      ),
    );

    await tester.tap(find.text('اختر قارئاً للاستماع'));
    await tester.pumpAndSettle();

    expect(find.text('Reciter catalog'), findsOneWidget);
  });
}
