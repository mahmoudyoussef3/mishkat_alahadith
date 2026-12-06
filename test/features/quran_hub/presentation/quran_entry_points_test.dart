import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/home/presentation/ui/widgets/home_quran_section.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/models/mushaf_reader_args.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_catalog.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/reciter_portrait.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/reciter_photos_use_case.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/catalog/quran_hub_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reciter_photos/reciter_photos_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/ui/screens/listen_player_screen.dart';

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

    await tester.tap(find.text('المصحف الكامل'));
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

  testWidgets('the player opens the surah being played in the mushaf', (
    tester,
  ) async {
    final audio = FakeListenPlayerRepo();
    final listen = listenCubit(player: audio);
    final hub = _CatalogRepo();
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
    await catalog.load();
    await listen.playSurah(2, reciter: alafasy);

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
        {
          Routes.mushafReader: (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments as MushafReaderArgs;
            return Scaffold(
              body: Text('mushaf ${args.initialPage} ${args.surahNumber}'),
            );
          },
        },
      ),
    );

    await tester.tap(find.byTooltip('قراءة السورة في المصحف'));
    await tester.pumpAndSettle();

    expect(find.text('mushaf 2 2'), findsOneWidget);
  });

  testWidgets('the player offers no mushaf for a surah of unknown page', (
    tester,
  ) async {
    final audio = FakeListenPlayerRepo();
    final listen = listenCubit(player: audio);
    final hub = _CatalogRepo(_baqarahWithoutPage);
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
    await catalog.load();
    await listen.playSurah(2, reciter: alafasy);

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
        const {},
      ),
    );

    expect(find.byTooltip('قراءة السورة في المصحف'), findsNothing);
  });
}

/// Al-Baqarah as a catalogue that names no pages leaves it.
const _baqarahWithoutPage = HubSurah(
  number: 2,
  nameArabic: 'البقرة',
  nameEnglish: 'Al-Baqarah',
  nameComplex: 'Al-Baqarah',
  revelationPlace: RevelationPlace.madinah,
  revelationOrder: 87,
  versesCount: 286,
  startPage: 0,
  endPage: 0,
  bismillahPre: true,
);

/// The catalogue of Al-Baqarah alone — by default as it opens on page 2.
class _CatalogRepo extends FakeQuranHubRepo {
  final HubSurah surah;

  _CatalogRepo([this.surah = baqarah]);

  @override
  Future<ApiResult<List<HubSurah>>> getSurahs() async =>
      ApiResult.success([surah]);

  @override
  Future<ApiResult<List<HubReciter>>> getReciters() async =>
      const ApiResult.success([alafasy]);

  @override
  Future<ApiResult<QuranLibraryInfo>> getLibraryInfo() async =>
      const ApiResult.failure(NetworkFailure());
}

const baqarah = HubSurah(
  number: 2,
  nameArabic: 'البقرة',
  nameEnglish: 'Al-Baqarah',
  nameComplex: 'Al-Baqarah',
  revelationPlace: RevelationPlace.madinah,
  revelationOrder: 87,
  versesCount: 286,
  startPage: 2,
  endPage: 49,
  bismillahPre: true,
);
