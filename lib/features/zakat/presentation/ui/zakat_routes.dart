/// The paths of the zakat screens. `Routes` in `core/routing` holds the
/// same values; the screens push these so the feature does not depend on
/// the app's route table.
abstract final class ZakatRoutes {
  static const String home = '/ummah/zakat';
  static const String calculator = '/ummah/zakat/calculator';
  static const String agriculture = '/ummah/zakat/agriculture';
  static const String guide = '/ummah/zakat/guide';
}
