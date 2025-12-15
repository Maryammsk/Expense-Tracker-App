// This is a basic Flutter widget test for MyExpense app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_expense_app/main.dart';

void main() {
  testWidgets('MyExpense app loads splash screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyExpenseApp());

    // Verify that the splash screen is displayed with the app title
    await tester.pumpAndSettle();
    expect(find.text('MyExpense'), findsWidgets);
  });
}
