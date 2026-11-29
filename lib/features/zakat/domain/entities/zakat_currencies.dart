/// The currencies offered for zakat amounts and prices.
abstract final class ZakatCurrencies {
  static const String defaultCode = 'EGP';

  /// The codes offered in the currency picker; the API supports each.
  static const List<String> common = [
    'EGP',
    'SAR',
    'AED',
    'KWD',
    'QAR',
    'BHD',
    'OMR',
    'JOD',
    'MAD',
    'DZD',
    'TND',
    'IQD',
    'USD',
    'EUR',
    'GBP',
    'TRY',
    'PKR',
    'INR',
    'BDT',
    'IDR',
    'MYR',
  ];

  static final RegExp _code = RegExp(r'^[A-Z]{3}$');

  /// Whether [code] is shaped as an ISO 4217 code, e.g. «EGP».
  static bool isValidCode(String code) => _code.hasMatch(code);
}
