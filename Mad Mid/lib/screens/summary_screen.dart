import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';

class SummaryScreen extends StatefulWidget {
  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  late Future<Map<String, dynamic>> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = _calculateSummary();
  }

  Future<Map<String, dynamic>> _calculateSummary() async {
    try {
      // Fetch all expenses
      final expenses = await ApiService.getExpenses();
      
      if (expenses.isEmpty) {
        return {
          'totalExpense': 0.0,
          'averageExpense': 0.0,
          'maxExpense': 0.0,
          'expenseCount': 0,
          'categoryTotal': <String, double>{},
        };
      }

      // Calculate summary locally
      double totalExpense = 0;
      double maxExpense = 0;
      final categoryTotal = <String, double>{};

      for (final expense in expenses) {
        final amount = (expense['amount'] as num).toDouble();
        totalExpense += amount;
        
        if (amount > maxExpense) {
          maxExpense = amount;
        }
        
        final category = expense['category'] as String;
        categoryTotal[category] = (categoryTotal[category] ?? 0) + amount;
      }

      return {
        'totalExpense': totalExpense,
        'averageExpense': expenses.isNotEmpty ? totalExpense / expenses.length : 0.0,
        'maxExpense': maxExpense,
        'expenseCount': expenses.length,
        'categoryTotal': categoryTotal,
      };
    } catch (e) {
      print('Error calculating summary: $e');
      return {
        'error': 'Failed to calculate summary: $e',
        'totalExpense': 0.0,
        'averageExpense': 0.0,
        'maxExpense': 0.0,
        'expenseCount': 0,
        'categoryTotal': <String, double>{},
      };
    }
  }

  void _refreshSummary() {
    setState(() {
      _summaryFuture = _calculateSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Monthly Summary"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshSummary,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Map<String, dynamic>>(
          future: _summaryFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 80, color: Colors.red),
                    const SizedBox(height: 20),
                    const Text('Error loading summary',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: ${snapshot.error}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          textAlign: TextAlign.center),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => _refreshSummary(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final summary = snapshot.data ?? {};

            if (summary.isEmpty || (summary['expenseCount'] as int? ?? 0) == 0) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 20),
                    const Text('No expenses added yet',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    const Text('Add some expenses to see your summary',
                        style: TextStyle(fontSize: 14, color: Colors.grey)),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                const Text(
                  "Expenses Summary",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SummaryRow(
                            'Total Expenses',
                            'PKR ${summary['totalExpense']?.toStringAsFixed(2) ?? '0.00'}'),
                        const SizedBox(height: 10),
                        SummaryRow(
                            'Average Expense',
                            'PKR ${summary['averageExpense']?.toStringAsFixed(2) ?? '0.00'}'),
                        const SizedBox(height: 10),
                        SummaryRow(
                            'Max Expense',
                            'PKR ${summary['maxExpense']?.toStringAsFixed(2) ?? '0.00'}'),
                        const SizedBox(height: 10),
                        SummaryRow(
                            'Total Count',
                            '${summary['expenseCount'] ?? 0}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Category Breakdown",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                // Pie Chart
                _buildPieChart(summary),
                const SizedBox(height: 20),
                // Category List
                Expanded(
                  child: ListView(
                    children: (summary['categoryTotal'] as Map<String, dynamic>?)
                            ?.entries
                            .map((entry) {
                          return Card(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 3,
                            child: ListTile(
                              leading: const Icon(Icons.pie_chart,
                                  color: Colors.deepPurple),
                              title: Text(entry.key,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              trailing: Text(
                                  'PKR ${entry.value.toStringAsFixed(2)}'),
                            ),
                          );
                        }).toList() ??
                        [],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPieChart(Map<String, dynamic> summary) {
    final categoryTotal = summary['categoryTotal'] as Map<String, dynamic>? ?? {};
    
    if (categoryTotal.isEmpty) {
      return const Center(
        child: Text('No category data available'),
      );
    }

    final List<PieChartSectionData> sections = [];
    final colors = [
      Colors.deepPurple,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.pink,
      Colors.cyan,
      Colors.amber,
    ];

    int colorIndex = 0;
    categoryTotal.forEach((category, amount) {
      final double percentage = (amount / (summary['totalExpense'] ?? 1)) * 100;
      sections.add(
        PieChartSectionData(
          color: colors[colorIndex % colors.length],
          value: amount.toDouble(),
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 100,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
      colorIndex++;
    });

    return Column(
      children: [
        Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Legend
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: List.generate(
            categoryTotal.length,
            (index) {
              final category = categoryTotal.keys.toList()[index];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    color: colors[index % colors.length],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple),
        ),
      ],
    );
  }
}
