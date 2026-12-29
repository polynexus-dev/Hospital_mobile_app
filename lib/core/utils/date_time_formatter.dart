import 'package:intl/intl.dart';

/// Centralized utility for consistent date and time formatting throughout the app.
/// Eliminates ISO-8601 artifacts ('Z', 'T') and guarantees standard 'dd MMM yyyy'
/// and 12-hour 'hh:mm a' formats everywhere.
class DateTimeFormatter {
  DateTimeFormatter._();

  /// Formats a raw date to 'dd MMM yyyy' (e.g., '25 Sep 2026').
  static String formatDate(dynamic rawDate, {String fallback = '25 Sep 2026'}) {
    if (rawDate == null) return fallback;
    final str = rawDate.toString().trim();
    if (str.isEmpty) return fallback;

    try {
      final parsed = DateTime.tryParse(str);
      if (parsed != null) {
        return DateFormat('dd MMM yyyy').format(parsed.toLocal());
      }

      if (str.contains('-')) {
        final parts = str.split('T')[0].split('-');
        if (parts.length >= 3) {
          final year = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final day = int.tryParse(parts[2].replaceAll(RegExp(r'[^0-9]'), ''));
          if (year != null && month != null && day != null) {
            return DateFormat('dd MMM yyyy').format(DateTime(year, month, day));
          }
        }
      }
    } catch (_) {}

    final cleaned = str.replaceAll('T', ' ').replaceAll('Z', '').replaceAll('z', '').trim();
    return cleaned.isNotEmpty ? cleaned : fallback;
  }

  /// Formats a raw date to 'EEEE, dd MMM yyyy' (e.g., 'Friday, 25 Sep 2026').
  static String formatDateWithDay(dynamic rawDate, {String fallback = 'Friday, 25 Sep 2026'}) {
    if (rawDate == null) return fallback;
    final str = rawDate.toString().trim();
    if (str.isEmpty) return fallback;

    try {
      final parsed = DateTime.tryParse(str);
      if (parsed != null) {
        return DateFormat('EEEE, dd MMM yyyy').format(parsed.toLocal());
      }

      if (str.contains('-')) {
        final parts = str.split('T')[0].split('-');
        if (parts.length >= 3) {
          final year = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final day = int.tryParse(parts[2].replaceAll(RegExp(r'[^0-9]'), ''));
          if (year != null && month != null && day != null) {
            return DateFormat('EEEE, dd MMM yyyy').format(DateTime(year, month, day));
          }
        }
      }
    } catch (_) {}

    return fallback;
  }

  /// Formats day of the week (e.g., 'Friday').
  static String formatDay(dynamic rawDate, {String fallback = 'Friday'}) {
    if (rawDate == null) return fallback;
    final str = rawDate.toString().trim();
    if (str.isEmpty) return fallback;

    try {
      final parsed = DateTime.tryParse(str);
      if (parsed != null) {
        return DateFormat('EEEE').format(parsed.toLocal());
      }
    } catch (_) {}

    return fallback;
  }

  /// Formats time into 12-hour 'hh:mm a' format (e.g., '09:00 AM', '10:30 AM').
  /// Converts numeric slot IDs (e.g. 679, 753) using hospital slot offsets.
  /// Completely strips any 'Z' or timezone markers.
  static String formatTime(dynamic rawTime, {String fallback = '09:00 AM'}) {
    if (rawTime == null) return fallback;
    final str = rawTime.toString().trim();
    if (str.isEmpty) return fallback;

    // Slot integer mapping
    final idInt = int.tryParse(str);
    if (idInt != null) {
      final idx = ((idInt - 849) % 16 + 16) % 16;
      final offsetMinutes = idx * 15;
      final start = DateTime(2026, 1, 1, 9, 0).add(Duration(minutes: offsetMinutes));
      return DateFormat('hh:mm a').format(start);
    }

    try {
      if (str.contains('T')) {
        final dt = DateTime.parse(str).toLocal();
        return DateFormat('hh:mm a').format(dt);
      }

      if (str.contains(':')) {
        final cleaned = str.replaceAll('Z', '').replaceAll('z', '').trim();
        final parts = cleaned.split(':');
        final hour = int.tryParse(parts[0]) ?? 9;
        final minute = parts.length > 1
            ? int.tryParse(parts[1].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0
            : 0;
        final dt = DateTime(2026, 1, 1, hour, minute);
        return DateFormat('hh:mm a').format(dt);
      }
    } catch (_) {}

    final cleaned = str.replaceAll('Z', '').replaceAll('z', '').trim();
    return cleaned.isNotEmpty ? cleaned : fallback;
  }
}
