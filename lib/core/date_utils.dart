class AppDateUtils {
  AppDateUtils._();

  /// Returns current UTC timestamp in ISO-8601 format: YYYY-MM-DDTHH:MM:SSZ
  static String nowUtcIso() {
    final now = DateTime.now().toUtc();
    return formatIsoDateTimeUtc(now);
  }

  /// Returns today's local date in ISO-8601 format: YYYY-MM-DD
  static String todayIso() => formatIsoDate(DateTime.now());

  static String formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatIsoDateTimeUtc(DateTime date) {
    final u = date.toUtc();
    final hh = u.hour.toString().padLeft(2, '0');
    final mm = u.minute.toString().padLeft(2, '0');
    final ss = u.second.toString().padLeft(2, '0');
    return '${formatIsoDate(u)}T$hh:$mm:${ss}Z';
  }

  /// Parses strict ISO date `YYYY-MM-DD` (or ISO datetime prefix) into DateTime.
  static DateTime? parseIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();
    final datePart = trimmed.length >= 10 ? trimmed.substring(0, 10) : trimmed;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(datePart);
    if (match == null) return null;
    final year = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final day = int.tryParse(match.group(3)!);
    if (year == null || month == null || day == null) return null;
    final dt = DateTime(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    return dt;
  }

  /// Parses Brazilian date `DD/MM/YYYY` into ISO `YYYY-MM-DD`.
  static String? brToIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(raw.trim());
    if (match == null) return null;
    final day = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final year = int.tryParse(match.group(3)!);
    if (year == null || month == null || day == null) return null;
    final dt = DateTime(year, month, day);
    if (dt.year != year || dt.month != month || dt.day != day) return null;
    return formatIsoDate(dt);
  }

  /// Formats ISO `YYYY-MM-DD` (or datetime) as `DD/MM/YYYY`.
  static String isoToBrDate(String? raw) {
    final dt = parseIsoDate(raw);
    if (dt == null) return raw ?? '-';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString().padLeft(4, '0');
    return '$d/$m/$y';
  }

  /// Formats ISO datetime as `DD/MM/YYYY HH:mm`.
  static String isoToBrDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return isoToBrDate(raw);
    final local = parsed.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final y = local.year.toString().padLeft(4, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $hh:$mm';
  }
}
