/// A curated set of surahs to listen to, like Quranify's collections.
///
/// The sets follow the Sunnah where it names surahs for a time or need
/// (Al-Kahf on Friday, Al-Mulk and As-Sajdah before sleep, the
/// mu'awwidhat for protection), plus a few classic groupings.
class SurahCollection {
  final String id;
  final String title;
  final String subtitle;
  final List<int> surahs;

  const SurahCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.surahs,
  });

  static const List<SurahCollection> all = [
    SurahCollection(
      id: 'friday',
      title: 'سنن يوم الجمعة',
      subtitle: 'الكهف والجمعة وما يُقرأ في فجرها',
      surahs: [18, 62, 32, 76, 87, 88],
    ),
    SurahCollection(
      id: 'sleep',
      title: 'قبل النوم',
      subtitle: 'الملك والسجدة والإسراء والزمر',
      surahs: [67, 32, 17, 39, 109, 112, 113, 114],
    ),
    SurahCollection(
      id: 'protection',
      title: 'التحصين والرقية',
      subtitle: 'الفاتحة والبقرة والمعوذات',
      surahs: [1, 2, 112, 113, 114],
    ),
    SurahCollection(
      id: 'morning',
      title: 'صباحك قرآن',
      subtitle: 'يس والرحمن والواقعة والملك',
      surahs: [36, 55, 56, 67],
    ),
    SurahCollection(
      id: 'stories',
      title: 'قصص الأنبياء',
      subtitle: 'يوسف ومريم والقصص وطه',
      surahs: [12, 19, 28, 20, 71, 11, 18],
    ),
    SurahCollection(
      id: 'long_seven',
      title: 'السبع الطوال',
      subtitle: 'من البقرة إلى التوبة',
      surahs: [2, 3, 4, 5, 6, 7, 9],
    ),
    SurahCollection(
      id: 'juz_amma',
      title: 'جزء عمّ',
      subtitle: 'من النبأ إلى الناس',
      surahs: [
        78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, //
        95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, //
        109, 110, 111, 112, 113, 114,
      ],
    ),
  ];
}
