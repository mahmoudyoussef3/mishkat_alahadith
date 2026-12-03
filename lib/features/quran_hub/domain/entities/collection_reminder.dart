/// A time a curated collection is suggested in a notification: every week
/// on [weekday], or every day when it has none, at [hour]:[minute] local
/// time.
class CollectionReminder {
  /// The id of the `SurahCollection` it suggests and opens when tapped.
  final String collectionId;

  /// [DateTime.monday] to [DateTime.sunday]; null for every day.
  final int? weekday;
  final int hour;
  final int minute;
  final String title;
  final String body;

  const CollectionReminder({
    required this.collectionId,
    required this.hour,
    required this.title,
    required this.body,
    this.weekday,
    this.minute = 0,
  });

  /// The collections the Sunnah ties to a time: Al-Kahf on Friday, the
  /// morning's surahs, and Al-Mulk and As-Sajdah before sleep.
  static const List<CollectionReminder> all = [
    CollectionReminder(
      collectionId: 'friday',
      weekday: DateTime.friday,
      hour: 10,
      title: 'سنن يوم الجمعة',
      body: 'جمعة مباركة، استمع إلى سورة الكهف وما يُقرأ يوم الجمعة',
    ),
    CollectionReminder(
      collectionId: 'morning',
      hour: 7,
      title: 'صباحك قرآن',
      body: 'ابدأ يومك بسماع يس والرحمن والواقعة',
    ),
    CollectionReminder(
      collectionId: 'sleep',
      hour: 22,
      title: 'قبل النوم',
      body: 'استمع إلى سورة الملك والسجدة قبل أن تنام',
    ),
  ];
}
