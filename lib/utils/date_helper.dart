import 'package:intl/intl.dart';

/// Kumpulan fungsi bantu untuk memformat tanggal dan waktu menggunakan package `intl`.
class DateHelper {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm');

  /// Format tanggal singkat, contoh: `20 Nov 2026`.
  static String formatDate(DateTime dateTime) {
    return _dateFormat.format(dateTime);
  }

  /// Format jam 24-jam, contoh: `08:30`.
  static String formatTime(DateTime dateTime) {
    return _timeFormat.format(dateTime);
  }

  /// Format tanggal dan jam lengkap, contoh: `20 Nov 2026, 08:30`.
  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }

  /// Format rentang jam, contoh: `08:00 – 12:00`.
  static String formatTimeRange(DateTime start, DateTime end) {
    return '${_timeFormat.format(start)} – ${_timeFormat.format(end)}';
  }
}
