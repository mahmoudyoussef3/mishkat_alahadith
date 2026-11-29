/// UmmahAPI: ALREADY IMPLEMENTED here, computed on the device — the
/// equivalent of `GET /api/today-hijri`. Date conversion, months, events and
/// the moon (`/api/hijri-date`, `/api/gregorian-date`, `/api/moon...`) live
/// in `features/islamic_calendar`.
abstract class HijriRepository {
  Future<void> initializeRemoteConfig();

  int getHijriDateOffset();
}
