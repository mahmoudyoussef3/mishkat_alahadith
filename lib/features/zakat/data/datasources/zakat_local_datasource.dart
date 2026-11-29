import 'package:shared_preferences/shared_preferences.dart';

/// The zakat settings kept on the device.
class ZakatLocalDataSource {
  static const String _currencyKey = 'zakat_currency';

  /// The currency code last chosen, or null if none was.
  Future<String?> getCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currencyKey);
  }

  Future<void> saveCurrency(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, code);
  }
}
