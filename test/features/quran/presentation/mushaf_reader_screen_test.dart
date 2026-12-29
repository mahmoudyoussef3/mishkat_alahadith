import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_scope.dart';
import 'package:mishkat_almasabih/core/theming/app_theme.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mushaf_palette.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/mushaf_reader_settings.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/tajweed_info.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_ayah_commentary_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_ayah_details_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_flowing_page_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_mushaf_settings_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_page_info_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_page_tajweed_counts_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_quran_bookmarks_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_surahs_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/save_last_read_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/quran_study_settings_use_cases.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/save_mushaf_settings_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/toggle_quran_bookmark_use_case.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/ayah_commentary/ayah_commentary_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/ayah_details/ayah_details_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/flowing_page/flowing_page_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/mushaf_reader/mushaf_reader_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/helpers/quran_ui_helpers.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/screens/mushaf_reader_screen.dart';
import 'package:mishkat_almasabih/features/quran/presentation/ui/widgets/reader/mushaf_reading_frame.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/hub_study.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_study_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_mutashabihat_cubit.dart';
import 'package:mushaf_text/mushaf_text.dart';

import '../../azkar/azkar_fakes.dart' show FakeAzkarAudioRepo, audioCubitFor;
import '../quran_fakes.dart';
import '../../quran_hub/quran_hub_fakes.dart';

class _GetSimilarVerses implements GetAyahMutashabihatUseCase {
  @override
  Future<ApiResult<MutashabihEntry?>> call(int surah, int ayah) async {
    if (surah != hamd.surahNumber || ayah != hamd.number) {
      return const ApiResult.success(null);
    }
    return const ApiResult.success(
      MutashabihEntry(
        verse: SimilarVerse(
          verseKey: '1:2',
          surah: 1,
          ayah: 2,
          surahNameArabic: 'الفاتحة',
          surahNameEnglish: 'Al-Fatihah',
          arabic: 'الحمد لله رب العالمين',
        ),
        similar: [
          SimilarVerse(
            verseKey: '6:45',
            surah: 6,
            ayah: 45,
            surahNameArabic: 'الأنعام',
            surahNameEnglish: "Al-An'am",
            arabic: 'فقطع دابر القوم الذين ظلموا والحمد لله رب العالمين',
          ),
        ],
      ),
    );
  }
}

/// The reader on [page], in a light app, with [settings] saved.
///
/// Only the reader's chrome is checked: the page itself loads the mushaf's
/// text from the package's assets, which these tests leave pending.
Future<MushafReaderCubit> _pumpReader(
  WidgetTester tester, {
  int page = 1,
  int? surahNumber,
  MushafReaderSettings settings = MushafReaderSettings.defaults,
  Map<int, List<TajweedRuleCount>> pageCounts = const {},
  FakeQuranRepo? quranRepo,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final quran = quranRepo ?? FakeQuranRepo(pageCounts: pageCounts);
  final reading = FakeQuranReadingRepo(settings: settings);
  final cubit = MushafReaderCubit(
    GetMushafSettingsUseCase(reading),
    SaveMushafSettingsUseCase(reading),
    GetSurahsUseCase(quran),
    GetPageInfoUseCase(quran),
    GetPageTajweedCountsUseCase(quran),
    GetQuranBookmarksUseCase(reading),
    ToggleQuranBookmarkUseCase(reading),
    SaveLastReadUseCase(reading),
  );
  await cubit.init(initialPage: page, surahNumber: surahNumber);
  final recitation = recitationCubit(quran: quran, reading: reading);
  addTearDown(recitation.close);
  // The mini player docked in the reader's bottom bar shows the azkar too.
  final azkarAudio = audioCubitFor(FakeAzkarAudioRepo());
  final listen = listenCubit();
  addTearDown(listen.close);
  addTearDown(azkarAudio.close);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder:
          (_, __) => MaterialApp(
            theme: AppTheme.lightTheme,
            home: AppPaletteScope(
              child: MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: cubit),
                  BlocProvider.value(value: recitation),
                  BlocProvider.value(value: azkarAudio),
                  BlocProvider.value(value: listen),
                ],
                child: MushafReaderScreen(
                  initialPage: page,
                  surahNumber: surahNumber,
                ),
              ),
            ),
          ),
    ),
  );
  await tester.pump();
  return cubit;
}

Slider _pageSlider(WidgetTester tester) =>
    tester.widget<Slider>(find.byType(Slider));

Color _readerBackground(WidgetTester tester) =>
    tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor!;

void main() {
  tearDown(() => ColorsManager.usePalette(AppPalette.light));

  testWidgets('names the surah, juz and page in the header', (tester) async {
    final cubit = await _pumpReader(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('سورة الفاتحة'), findsOneWidget);
    expect(find.text('الجزء ١ · الصفحة ١'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('the header has no tajweed switch', (tester) async {
    final cubit = await _pumpReader(tester);

    expect(find.byTooltip('تلوين أحكام التجويد'), findsNothing);
    expect(find.byTooltip('إخفاء ألوان التجويد'), findsNothing);
    await cubit.close();
  });

  group('page slider', () {
    testWidgets('spans only the pages of the open surah', (tester) async {
      final cubit = await _pumpReader(tester, page: 30);

      final slider = _pageSlider(tester);
      expect(slider.min, 2);
      expect(slider.max, 49);
      expect(slider.value, 30);
      await cubit.close();
    });

    testWidgets('spans the surah opened on a page another surah opens', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester, page: 106, surahNumber: 5);

      final slider = _pageSlider(tester);
      expect(slider.min, 106);
      expect(slider.max, 127);
      await cubit.close();
    });

    testWidgets('dragged to its end, turns to the surah\'s last page', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester, page: 30);

      // Right to left, so the surah's end is on the left.
      await tester.drag(find.byType(Slider), const Offset(-1000, 0));
      await tester.pumpAndSettle();

      expect((cubit.state as MushafReaderReady).page, 49);
      await cubit.close();
    });

    testWidgets('spans the next surah once the open one is read', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester, page: 106);
      expect(_pageSlider(tester).max, 106);

      cubit.onPageChanged(107);
      await tester.pumpAndSettle();

      final slider = _pageSlider(tester);
      expect(slider.min, 106);
      expect(slider.max, 127);
      await cubit.close();
    });

    testWidgets('is still for a surah on a single page', (tester) async {
      final cubit = await _pumpReader(tester);

      expect(tester.takeException(), isNull);
      expect(_pageSlider(tester).onChanged, isNull);
      await cubit.close();
    });
  });

  testWidgets('retrying a failed load keeps the surah opened', (tester) async {
    final quran = FakeQuranRepo(failSurahs: true);
    final cubit = await _pumpReader(
      tester,
      page: 106,
      surahNumber: 5,
      quranRepo: quran,
    );
    quran.failSurahs = false;

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    expect((cubit.state as MushafReaderReady).readingSurah, maidah);
    await cubit.close();
  });

  testWidgets('the page keeps most of the screen below the bars', (
    tester,
  ) async {
    final cubit = await _pumpReader(tester);

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final page = tester.getSize(find.byType(PageView));
    expect(page.height, greaterThan(screen.height * 0.75));
    await cubit.close();
  });

  testWidgets('the printed text is inset inside the reading frame', (
    tester,
  ) async {
    final cubit = await _pumpReader(tester);
    final page = find.byType(MushafPage).first;
    final frame = find.ancestor(
      of: page,
      matching: find.byType(MushafReadingFrame),
    );

    final pageBounds = tester.getRect(page);
    final frameBounds = tester.getRect(frame);
    expect(pageBounds.left, greaterThan(frameBounds.left));
    expect(pageBounds.right, lessThan(frameBounds.right));
    expect(pageBounds.top, greaterThan(frameBounds.top));
    expect(pageBounds.bottom, lessThan(frameBounds.bottom));
    await cubit.close();
  });

  testWidgets('follows the app on automatic paper', (tester) async {
    final cubit = await _pumpReader(tester);

    expect(_readerBackground(tester), MushafPalette.light.paper);
    await cubit.close();
  });

  testWidgets('keeps night paper dark inside a light app', (tester) async {
    final cubit = await _pumpReader(
      tester,
      settings: const MushafReaderSettings(themeMode: MushafThemeMode.night),
    );

    expect(tester.takeException(), isNull);
    expect(_readerBackground(tester), MushafPalette.dark.paper);
    await cubit.close();
  });

  testWidgets('the settings sheet repaints in the paper chosen in it', (
    tester,
  ) async {
    final cubit = await _pumpReader(tester);
    await tester.tap(find.byTooltip('إعدادات القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('لون الصفحة'), findsOneWidget);

    await tester.tap(find.text('ليلي'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      (cubit.state as MushafReaderReady).settings.themeMode,
      MushafThemeMode.night,
    );
    expect(
      AppPaletteOverride.of(tester.element(find.text('لون الصفحة'))),
      same(AppPalette.dark),
    );
    expect(_readerBackground(tester), MushafPalette.dark.paper);
    await cubit.close();
  });

  testWidgets('goes to the page typed into the page dialog', (tester) async {
    final cubit = await _pumpReader(tester);
    await tester.tap(find.byTooltip('الانتقال إلى صفحة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '٥٠');
    await tester.tap(find.text('انتقال'));
    await tester.pumpAndSettle();

    expect((cubit.state as MushafReaderReady).page, 50);
    await cubit.close();
  });

  testWidgets('the page dialog starts on the current page', (tester) async {
    final cubit = await _pumpReader(tester);
    await tester.tap(find.byTooltip('الانتقال إلى صفحة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('انتقال'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect((cubit.state as MushafReaderReady).page, 1);
    await cubit.close();
  });

  testWidgets('screen readers can open the page dialog from the page chip', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final cubit = await _pumpReader(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('الانتقال إلى صفحة'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    await cubit.close();
    semantics.dispose();
  });

  group('page rules', () {
    const tajweedOn = MushafReaderSettings(tajweedEnabled: true);

    Future<void> openRules(WidgetTester tester) async {
      await tester.tap(find.byTooltip('أحكام التجويد في الصفحة'));
      await tester.pumpAndSettle();
    }

    testWidgets('lists each rule with how often it occurs', (tester) async {
      final cubit = await _pumpReader(
        tester,
        settings: tajweedOn,
        pageCounts: {
          1: const [TajweedRuleCount(ruleKey: 'ikhfa', count: 3)],
        },
      );
      await openRules(tester);

      expect(find.text('٣ مواضع'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await cubit.close();
    });

    testWidgets('says so when none of the rules can be coloured', (
      tester,
    ) async {
      final cubit = await _pumpReader(
        tester,
        settings: tajweedOn,
        pageCounts: {
          1: const [TajweedRuleCount(ruleKey: 'notARule', count: 2)],
        },
      );
      await openRules(tester);

      expect(find.text('لا توجد أحكام ملوّنة في هذه الصفحة'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('offers to switch the colouring on', (tester) async {
      final cubit = await _pumpReader(
        tester,
        settings: const MushafReaderSettings(tajweedEnabled: false),
      );
      await openRules(tester);

      await tester.tap(find.text('تلوين أحكام التجويد'));
      await tester.pumpAndSettle();

      expect(
        (cubit.state as MushafReaderReady).settings.tajweedEnabled,
        isTrue,
      );
      await cubit.close();
    });
  });

  group('text size', () {
    setUp(() {
      final quran = FakeQuranRepo();
      getIt
        ..registerFactory<FlowingPageCubit>(
          () => FlowingPageCubit(GetFlowingPageUseCase(quran)),
        )
        ..registerFactory<AyahDetailsCubit>(
          () => AyahDetailsCubit(GetAyahDetailsUseCase(quran)),
        )
        ..registerFactoryParam<AyahMutashabihatCubit, int, int>(
          (surah, ayah) =>
              AyahMutashabihatCubit(_GetSimilarVerses(), surah, ayah),
        )
        ..registerFactory<AyahCommentaryCubit>(() {
          final reading = FakeQuranReadingRepo();
          return AyahCommentaryCubit(
            GetCommentarySettingsUseCase(reading),
            SaveCommentarySettingsUseCase(reading),
            GetAyahCommentaryUseCase(FakeQuranCloudRepo()),
          );
        });
    });
    tearDown(() => getIt.reset());

    const flowing = MushafReaderSettings(
      layoutMode: MushafLayoutMode.flowing,
      fontScale: QuranFontScale.large,
    );

    Finder flowingText(String containing) => find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText().contains(containing),
    );

    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.byTooltip('إعدادات القراءة'));
      await tester.pumpAndSettle();
    }

    /// Scrolls the settings sheet, which builds its rows lazily, to [finder].
    Future<void> scrollSettingsTo(WidgetTester tester, Finder finder) =>
        tester.scrollUntilVisible(
          finder,
          150,
          scrollable:
              find
                  .ancestor(
                    of: find.text('لون الصفحة'),
                    matching: find.byType(Scrollable),
                  )
                  .first,
        );

    testWidgets('the flowing layout shows the page as running text', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester, settings: flowing);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(MushafPage), findsNothing);
      expect(find.text('سُورَةُ الفاتحة'), findsOneWidget);
      expect(
        find.ancestor(
          of: flowingText(hamd.text),
          matching: find.byType(MushafReadingFrame),
        ),
        findsOneWidget,
      );
      expect(flowingText(hamd.text), findsOneWidget);
      await cubit.close();
    });

    testWidgets('the flowing layout draws the ayahs at the chosen size', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester, settings: flowing);
      await tester.pump();

      final text = tester.widget<RichText>(flowingText(hamd.text));
      expect(text.text.style?.fontSize, quranFontSize(QuranFontScale.large));
      await cubit.close();
    });

    testWidgets('tapping a word of the flowing text selects its ayah', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester, settings: flowing);
      await tester.pump();

      await tester.tap(flowingText(hamd.text));
      await tester.pump();

      expect(
        (cubit.state as MushafReaderReady).selectedAyahId,
        anyOf(basmalah.id, hamd.id),
      );
      await tester.pumpAndSettle();
      await cubit.close();
    });

    testWidgets('shows similar verses in the tapped ayah sheet', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester);
      addTearDown(cubit.close);

      tester.widget<MushafPage>(find.byType(MushafPage).first).onAyahTap!(
        hamd.id,
      );
      await tester.pumpAndSettle();

      expect(find.text('المتشابهات'), findsOneWidget);
      expect(find.text('سورة الأنعام · الآية ٤٥'), findsOneWidget);
    });

    testWidgets('hides the similar verses section when there are no matches', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester);
      addTearDown(cubit.close);

      tester.widget<MushafPage>(find.byType(MushafPage).first).onAyahTap!(
        basmalah.id,
      );
      await tester.pumpAndSettle();

      expect(find.text('المتشابهات'), findsNothing);
      expect(find.text('التفسير'), findsOneWidget);
    });

    testWidgets('the settings switch the reader to flowing text', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester);
      await openSettings(tester);

      await tester.tap(find.text('نص متدفق'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        (cubit.state as MushafReaderReady).settings.layoutMode,
        MushafLayoutMode.flowing,
      );
      expect(find.byType(MushafPage), findsNothing);
      await cubit.close();
    });

    testWidgets('the larger button steps the size up', (tester) async {
      final cubit = await _pumpReader(tester, settings: flowing);
      await openSettings(tester);
      final larger = find.byTooltip('تكبير الخط');
      await scrollSettingsTo(tester, larger);
      await tester.pumpAndSettle();

      await tester.tap(larger);
      await tester.pumpAndSettle();

      expect(
        (cubit.state as MushafReaderReady).settings.fontScale,
        QuranFontScale.extraLarge,
      );
      await cubit.close();
    });

    testWidgets('the printed page explains where the size applies', (
      tester,
    ) async {
      final cubit = await _pumpReader(tester);
      await openSettings(tester);
      final hint = find.textContaining('فيُطبَّق الحجم على النص المتدفق');
      await scrollSettingsTo(tester, hint);

      expect(hint, findsOneWidget);
      await cubit.close();
    });
  });

  testWidgets('rejects a page outside the mushaf', (tester) async {
    final cubit = await _pumpReader(tester);
    await tester.tap(find.byTooltip('الانتقال إلى صفحة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '700');
    await tester.tap(find.text('انتقال'));
    await tester.pump();

    expect(find.text('أدخل رقمًا من ١ إلى ٦٠٤'), findsOneWidget);
    expect((cubit.state as MushafReaderReady).page, 1);
    await cubit.close();
  });
}
