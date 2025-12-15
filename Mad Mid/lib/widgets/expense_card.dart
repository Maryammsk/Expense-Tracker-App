import 'package:flutter/material.dart';

class ExpenseCard extends StatelessWidget {
  final String category;
  final String amount;
  final String date;
  final String notes;

  const ExpenseCard({
    Key? key,
    required this.category,
    required this.amount,
    required this.date,
    required this.notes,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 4,
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple.shade100,
          child: Icon(Icons.money, color: Colors.deepPurple),
        ),
        title: Text(
          "$category - $amount",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text("$date | $notes"),
        trailing: Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
      ),
    );
  }
}
