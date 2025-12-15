/// App-wide constants for MyExpense application
class AppConstants {
  // API Configuration
  static const String apiBaseUrl = 'http://localhost:8080/api';
  static const String apiTimeout = '30';

  // Expense Categories
  static const List<String> expenseCategories = [
    'Food',
    'Transportation',
    'Entertainment',
    'Utilities',
    'Healthcare',
    'Education',
    'Shopping',
    'Other',
  ];

  // Colors (matching Material Design)
  static const String primaryColor = '#6F42C1'; // Deep Purple
  static const String secondaryColor = '#FF9800'; // Orange
  static const String successColor = '#4CAF50'; // Green
  static const String warningColor = '#FFC107'; // Amber
  static const String dangerColor = '#F44336'; // Red

  // Category Colors Map
  static const Map<String, int> categoryColors = {
    'Food': 0xFFFF6B6B,
    'Transportation': 0xFF4ECDC4,
    'Entertainment': 0xFFFFE66D,
    'Utilities': 0xFF95E1D3,
    'Healthcare': 0xFFC7CEEA,
    'Education': 0xFFB4A7D6,
    'Shopping': 0xFFFFAFA0,
    'Other': 0xFFA8DADC,
  };

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String lastSyncKey = 'last_sync_time';

  // Pagination
  static const int pageSize = 20;

  // Date Formats
  static const String dateFormat = 'yyyy-MM-dd';
  static const String dateTimeFormat = 'yyyy-MM-dd HH:mm';
  static const String displayDateFormat = 'MMM dd, yyyy';

  // Validation Rules
  static const int minPasswordLength = 6;
  static const int maxNameLength = 100;
  static const double maxExpenseAmount = 999999.99;

  // Chart Configuration
  static const int chartAnimationDuration = 800;
  static const double chartFontSize = 12.0;
}
