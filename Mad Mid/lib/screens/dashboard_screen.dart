import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = _loadSummary();
  }

  Future<Map<String, dynamic>> _loadSummary() async {
    try {
      final expenses = await ApiService.getExpenses();
      
      if (expenses.isEmpty) {
        return {
          'totalExpense': 0.0,
          'expenseCount': 0,
          'monthlyAverage': 0.0,
          'topCategory': 'N/A',
        };
      }

      double totalExpense = 0;
      final categoryTotal = <String, double>{};

      for (final expense in expenses) {
        final amount = (expense['amount'] as num).toDouble();
        totalExpense += amount;
        final category = expense['category'] as String;
        categoryTotal[category] = (categoryTotal[category] ?? 0) + amount;
      }

      final topCategory = categoryTotal.isEmpty
          ? 'N/A'
          : categoryTotal.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      return {
        'totalExpense': totalExpense,
        'expenseCount': expenses.length,
        'monthlyAverage': totalExpense / (expenses.length > 0 ? expenses.length : 1),
        'topCategory': topCategory,
      };
    } catch (e) {
      print('Error loading summary: $e');
      return {
        'totalExpense': 0.0,
        'expenseCount': 0,
        'monthlyAverage': 0.0,
        'topCategory': 'Error',
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("MyExpense Dashboard"),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _summaryFuture,
          builder: (context, snapshot) {
            final summary = snapshot.data ?? {
              'totalExpense': 0.0,
              'expenseCount': 0,
              'monthlyAverage': 0.0,
              'topCategory': 'N/A',
            };

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Statistics Cards
                  const Text(
                    "Financial Overview",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildStatisticsRow(summary),
                  const SizedBox(height: 32),

                  // Action Cards
                  const Text(
                    "Quick Actions",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildActionCards(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatisticsRow(Map<String, dynamic> summary) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildStatCard(
            title: "Total Expenses",
            value: "PKR ${summary['totalExpense']?.toStringAsFixed(2) ?? '0.00'}",
            icon: Icons.trending_down,
            color: Colors.redAccent,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: "Transactions",
            value: "${summary['expenseCount'] ?? 0}",
            icon: Icons.receipt,
            color: Colors.blueAccent,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: "Average Spend",
            value: "PKR ${summary['monthlyAverage']?.toStringAsFixed(2) ?? '0.00'}",
            icon: Icons.bar_chart,
            color: Colors.orangeAccent,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            title: "Top Category",
            value: "${summary['topCategory'] ?? 'N/A'}",
            icon: Icons.category,
            color: Colors.greenAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActionCards(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildActionCard(
          context,
          title: "Add Expense",
          icon: Icons.add_circle_outline,
          route: '/add_expense',
          color: Colors.deepPurpleAccent,
          description: "Record new expense",
        ),
        _buildActionCard(
          context,
          title: "View Expenses",
          icon: Icons.list_alt,
          route: '/expense_list',
          color: Colors.orangeAccent,
          description: "See all expenses",
        ),
        _buildActionCard(
          context,
          title: "Analytics",
          icon: Icons.bar_chart,
          route: '/summary',
          color: Colors.greenAccent,
          description: "View summary charts",
        ),
        _buildActionCard(
          context,
          title: "Profile",
          icon: Icons.person,
          route: '/profile',
          color: Colors.pinkAccent,
          description: "Manage account",
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String route,
    required Color color,
    required String description,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Card(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
