/// Locale-independent formatting helpers (the API sends money as decimal strings).
abstract final class Fmt {
  static String _two(int v) => v.toString().padLeft(2, '0');

  /// `14.9` + `AZN` → `14.90 ₼`.
  static String money(String amount, String currency) {
    final value = double.tryParse(amount) ?? 0;
    final symbol = switch (currency) {
      'AZN' => '₼',
      'USD' => r'$',
      'EUR' => '€',
      'TRY' => '₺',
      _ => currency,
    };
    return '${value.toStringAsFixed(2)} $symbol';
  }

  static bool isZero(String amount) => (double.tryParse(amount) ?? 0) == 0;

  static String date(DateTime value) {
    final d = value.toLocal();
    return '${_two(d.day)}.${_two(d.month)}.${d.year}';
  }

  static String time(DateTime value) {
    final d = value.toLocal();
    return '${_two(d.hour)}:${_two(d.minute)}';
  }

  static String dateTime(DateTime value) => '${date(value)} ${time(value)}';

  /// Calendar date sent by the API as an instant at UTC midnight (e.g. `redemptionDate`).
  static String calendarDate(DateTime value) {
    final d = value.toUtc();
    return '${_two(d.day)}.${_two(d.month)}.${d.year}';
  }

  /// Distance as (value, isKm) so the caller picks the localized unit.
  static (String, bool) distance(num meters) {
    if (meters < 1000) return ('${meters.round()}', false);
    final km = meters / 1000;
    return (km >= 10 ? km.round().toString() : km.toStringAsFixed(1), true);
  }
}
