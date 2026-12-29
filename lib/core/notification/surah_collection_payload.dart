/// Which curated collection a tapped reminder opens.
///
/// Carried as a string, `surah_collection:<collectionId>`.
class SurahCollectionPayload {
  static const String _prefix = 'surah_collection';

  /// Ids are lowercase words joined by underscores, such as `juz_amma`.
  static final RegExp _id = RegExp(r'^[a-z][a-z0-9_]*$');

  final String collectionId;

  const SurahCollectionPayload(this.collectionId);

  String encode() => '$_prefix:$collectionId';

  /// The payload [value] encodes, or null when it is anything else — such as
  /// the payload of another kind of notification.
  static SurahCollectionPayload? tryParse(String? value) {
    final parts = value?.split(':');
    if (parts == null || parts.length != 2 || parts.first != _prefix) {
      return null;
    }
    final id = parts.last;
    return _id.hasMatch(id) ? SurahCollectionPayload(id) : null;
  }

  @override
  bool operator ==(Object other) =>
      other is SurahCollectionPayload && other.collectionId == collectionId;

  @override
  int get hashCode => collectionId.hashCode;
}
