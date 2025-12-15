import 'package:intl/intl.dart';

/// Utility class for date formatting and manipulation
class DateFormatter {
  /// Format date as "MMM dd, yyyy" (e.g., "Jan 15, 2024")
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Format date as "yyyy-MM-dd" for API
  static String formatDateForApi(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Format datetime as "MMM dd, yyyy - HH:mm" (e.g., "Jan 15, 2024 - 14:30")
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy - HH:mm').format(dateTime);
  }

  /// Format time as "HH:mm" (e.g., "14:30")
  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  /// Get relative time string (e.g., "2 days ago")
  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Check if date is this month
  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  /// Check if date is this year
  static bool isThisYear(DateTime date) {
    return date.year == DateTime.now().year;
  }

  /// Get month name from number (1-12)
  static String getMonthName(int month) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  /// Get short month name (Jan, Feb, etc.)
  static String getShortMonthName(int month) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  /// Parse date string from API
  static DateTime parseApiDate(String dateString) {
    return DateTime.parse(dateString);
  }

  /// Get date range for current month
  static DateRange getCurrentMonthRange() {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);
    return DateRange(firstDay, lastDay);
  }

  /// Get date range for current year
  static DateRange getCurrentYearRange() {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, 1, 1);
    final lastDay = DateTime(now.year, 12, 31);
    return DateRange(firstDay, lastDay);
  }

  /// Get date range for last N days
  static DateRange getLastNDaysRange(int days) {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    return DateRange(startDate, now);
  }
}

/// Simple date range class
class DateRange {
  final DateTime start;
  final DateTime end;

  DateRange(this.start, this.end);

  String get formattedStart => DateFormatter.formatDateForApi(start);
  String get formattedEnd => DateFormatter.formatDateForApi(end);
}
