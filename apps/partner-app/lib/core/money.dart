/// Currencies that do not have two decimals.
const _digits = {
  'JPY': 0,
  'KRW': 0,
  'VND': 0,
  'CLP': 0,
  'ISK': 0,
  'KWD': 3,
  'BHD': 3,
  'OMR': 3,
  'JOD': 3,
  'TND': 3,
};

/// Shows minor units with the decimals of the currency: 1250 USD is "12.50 USD".
String formatMoney(int minor, String currency) {
  final digits = _digits[currency] ?? 2;
  if (digits == 0) return '$minor $currency';
  final text = minor.toString().padLeft(digits + 1, '0');
  final split = text.length - digits;
  return '${text.substring(0, split)}.${text.substring(split)} $currency';
}
