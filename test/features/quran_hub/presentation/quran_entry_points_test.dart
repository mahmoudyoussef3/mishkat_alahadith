import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/mushaf_palette.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_quran_section.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_ayah.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_surah.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/tajweed_info.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_flowing_page_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_mushaf_settings_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_surahs_use_case.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/flowing_text.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/reader/flowing_page_item.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_listening.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/reciter_portrait.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/reciter_photos_use_case.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/catalog/quran_hub_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/player/player_mushaf_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reciter_photos/reciter_photos_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/listen_player_screen.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/widgets/player/player_text_view.dart';

import '../../quran/quran_fakes.dart' as mushaf;
import '../quran_hub_fakes.dart';

class _NoPhotos implements GetReciterPhotosUseCase {
  @override
  Future<ApiResult<Map<int, ReciterPortrait>>> call() async =>
      const ApiResult.success({});
}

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

  testWidgets(
    'player opens the flowing Mushaf on warm paper at the recited ayah',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const surah = QuranSurah(
        number: 2,
        nameArabic: 'البقرة',
        nameEnglish: 'Al-Baqarah',
        ayahCount: 7,
        startPage: 2,
        endPage: 3,
      );
      final repo = mushaf.FakeQuranRepo(
        surahs: [mushaf.fatihah, surah],
        ayahs: [
          for (var ayah = 1; ayah <= 7; ayah++)
            QuranAyah(
              id: ayah + 7,
              surahNumber: 2,
              number: ayah,
              juz: 1,
              page: ayah <= 6 ? 2 : 3,
              text: List.filled(5, mushaf.hamd.text).join(' '),
            ),
        ],
        tajweed: const {
          14: [TajweedSegment(start: 0, end: 2, ruleKey: 'ghunnah')],
        },
      );
      getIt.registerFactory(
        () => PlayerMushafCubit(
          GetSurahsUseCase(repo),
          GetMushafSettingsUseCase(mushaf.FakeQuranReadingRepo()),
          GetFlowingPageUseCase(repo),
        ),
      );
      addTearDown(() => getIt.unregister<PlayerMushafCubit>());
      final audio = FakeListenPlayerRepo();
      final listen = listenCubit(player: audio);
      final hub = FakeQuranHubRepo();
      final photos = ReciterPhotosCubit(_NoPhotos());
      final downloads = downloadsCubit(hub: hub);
      final catalog = QuranCatalogCubit(
        GetHubSurahsUseCase(hub),
        GetHubRecitersUseCase(hub),
        GetQuranLibraryInfoUseCase(hub),
      );
      addTearDown(() async {
        await listen.close();
        await audio.dispose();
        await catalog.close();
        await photos.close();
        await downloads.close();
      });
      await listen.preview(
        const ListenTrack(
          surahNumber: 2,
          surahNameArabic: 'البقرة',
          surahNameEnglish: 'Al-Baqarah',
          reciter: alafasy,
          url: 'https://audio.test/1/2/7.mp3',
          ayah: 7,
        ),
      );

      await tester.pumpWidget(
        _host(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: listen),
              BlocProvider.value(value: catalog),
              BlocProvider.value(value: photos),
              BlocProvider.value(value: downloads),
            ],
            child: const ListenPlayerScreen(),
          ),
          {},
        ),
      );

      audio.playback.add(
        const ListenPlayback(status: ListenStatus.playing, entry: 0),
      );
      await tester.pump();
      await tester.tap(find.byTooltip('عرض نص السورة'));
      await tester.pumpAndSettle();

      final panel = find.byType(PlayerTextView);
      final section = find.byWidgetPredicate(
        (widget) => widget is FlowingSectionText && widget.selectedAyahId == 14,
      );
      final verse = tester.widget<FlowingSectionText>(section);
      final paragraph = find.descendant(
        of: section,
        matching: find.byType(RichText),
      );
      final span = tester.widget<RichText>(paragraph).text;
      expect(verse.colors.paper, MushafPalette.light.paper);
      expect(
        Scaffold.of(tester.element(panel)).widget.backgroundColor,
        MushafPalette.light.paper,
      );
      expect(span.toPlainText(), contains(ayahMarkerText(7)));
      expect(verse.tajweed, isTrue);
      final scroll = find.descendant(
        of: panel,
        matching: find.byType(Scrollable),
      );
      expect(
        tester.state<ScrollableState>(scroll).position.pixels,
        greaterThan(0),
      );
      expect(tester.getRect(paragraph).overlaps(tester.getRect(panel)), isTrue);
      expect(find.byTooltip('إخفاء نص السورة').hitTestable(), findsOneWidget);
    },
  );
}
