class Routes {
  static const String splashScreen = '/splashScreen';
  static const String onBoardingScreen = '/onBoardingScreen';
  static const String loginScreen = '/loginScreen';
  static const String mainNavigationScreen = '/mainNavigationScreen';
  static const String signupScreen = '/signupScreen';
  static const String bookChaptersScreen = '/bookChaptersScreen';
  static const String chapterAhadithsScreen = '/chapterAhadithsScreen';
  static const String publicSearchSCreen = '/publicSearchSCreen';

  static const String filterResultSearch = '/filterResultSearch';

  static const String hadithOfTheDay = '/hadithOfTheDay';
  static const String serag = '/serag';
  static const String sirajAnalysis = '/sirajAnalysis';
  static const String profileScreen = '/profileScreen';
  static const String bookmarkScreen = '/bookmarkScreen';
  static const String searchScreen = '/searchScreen';
  static const String libraryScreen = '/libraryScreen';
  static const String hadithDetail = '/hadith';

  static const String homeScreen = '/homeScreen';
  static const String usersSuggestions = '/usersSuggestions';

  static const String aboutUs = '/aboutUs';

  static const String dailyZekrScreen = '/dailyZekr';
  static const String prayerTimesScreen = '/prayerTimes';
  static const String qiblahFinder = '/qiblahFinder';
  static const String categoriesScreen = '/categoriesScreen';
  static const String ahadithListScreen = '/ahadithListScreen';
  static const String shareHadithLink = '/api/hadith';
  // Not under '/api/hadith/': AppRouter reads those names as explained
  // hadith ids.
  static const String shareBookHadithLink = '/shareBookHadithLink';

  static const String quranScreen = '/quran';
  static const String offlineMushaf = '/quran/offline';
  static const String quranAudio = '/quran/audio';
  static const String mushafReader = '/quran/reader';
  static const String quranSearch = '/quran/search';
  static const String tajweedGuide = '/quran/tajweedGuide';
  static const String surahTafsir = '/quran/tafsir';

  static const String azkarScreen = '/azkar';
  static const String azkarReader = '/azkar/reader';

  // Quran reading, listening and study.
  static const String quranWird = '/quranWird';
  static const String quranHub = '/quranHub';
  static const String quranHubReciters = '/quranHub/reciters';
  static const String quranHubReciter = '/quranHub/reciter';
  static const String quranHubPlayer = '/quranHub/player';
  static const String quranHubAyah = '/quranHub/ayah';
  static const String quranHubCollection = '/quranHub/collection';
  static const String quranHubJuz = '/quranHub/juz';
  static const String quranHubTafsir = '/quranHub/tafsir';
  static const String quranHubMutashabihat = '/quranHub/mutashabihat';
  static const String quranHubSurahMutashabihat =
      '/quranHub/mutashabihat/surah';

  // UmmahAPI tools.
  static const String islamicTools = '/islamicTools';
  static const String ummahApiStatus = '/ummahApiStatus';

  static const String hadithExplorer = '/ummah/hadith';
  static const String hadithExplorerCollection = '/ummah/hadith/collection';
  static const String hadithExplorerDetail = '/ummah/hadith/detail';
  static const String hadithExplorerSearch = '/ummah/hadith/search';

  static const String duasHome = '/ummah/duas';
  static const String duasCategory = '/ummah/duas/category';
  static const String duasDetail = '/ummah/duas/detail';
  static const String duasSearch = '/ummah/duas/search';

  static const String asmaUlHusna = '/ummah/asma';
  static const String asmaUlHusnaDetail = '/ummah/asma/detail';

  static const String islamicNames = '/ummah/names';
  static const String islamicNameDetail = '/ummah/names/detail';

  static const String zakat = '/ummah/zakat';
  static const String zakatCalculator = '/ummah/zakat/calculator';
  static const String zakatAgriculture = '/ummah/zakat/agriculture';
  static const String zakatGuide = '/ummah/zakat/guide';

  static const String islamicCalendar = '/ummah/calendar';
  static const String islamicCalendarConverter = '/ummah/calendar/converter';
  static const String islamicCalendarMonths = '/ummah/calendar/months';
  static const String islamicCalendarEvents = '/ummah/calendar/events';
  static const String islamicCalendarMoon = '/ummah/calendar/moon';

  static const String prayerTimetable = '/ummah/prayer';
  static const String prayerTimetableMonth = '/ummah/prayer/month';
  static const String prayerTimetableRamadan = '/ummah/prayer/ramadan';
}
