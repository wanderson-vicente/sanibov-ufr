class AppNumberUtils {
  AppNumberUtils._();

  /// Parses decimal input accepting both comma (`450,5`) and dot (`450.5`).
  static double? parseDecimal(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  /// Formats decimal number using pt-BR comma separator (`450,5`).
  static String formatDecimalBr(double value, {int decimals = 1}) {
    return value.toStringAsFixed(decimals).replaceAll('.', ',');
  }
}
