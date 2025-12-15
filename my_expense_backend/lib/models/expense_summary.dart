class ExpenseSummary {
  final String userId;
  final double totalExpense;
  final double averageExpense;
  final double maxExpense;
  final String maxExpenseCategory;
  final int expenseCount;
  final Map<String, double> categoryTotal;
  final DateTime startDate;
  final DateTime endDate;

  ExpenseSummary({
    required this.userId,
    required this.totalExpense,
    required this.averageExpense,
    required this.maxExpense,
    required this.maxExpenseCategory,
    required this.expenseCount,
    required this.categoryTotal,
    required this.startDate,
    required this.endDate,
  });

  factory ExpenseSummary.fromJson(Map<String, dynamic> json) {
    final categoryMap = (json['categoryTotal'] as Map<String, dynamic>);
    final categoryTotal = categoryMap.map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );

    return ExpenseSummary(
      userId: json['userId'] as String,
      totalExpense: (json['totalExpense'] as num).toDouble(),
      averageExpense: (json['averageExpense'] as num).toDouble(),
      maxExpense: (json['maxExpense'] as num).toDouble(),
      maxExpenseCategory: json['maxExpenseCategory'] as String,
      expenseCount: json['expenseCount'] as int,
      categoryTotal: categoryTotal,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'totalExpense': totalExpense,
      'averageExpense': averageExpense,
      'maxExpense': maxExpense,
      'maxExpenseCategory': maxExpenseCategory,
      'expenseCount': expenseCount,
      'categoryTotal': categoryTotal,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }
}
