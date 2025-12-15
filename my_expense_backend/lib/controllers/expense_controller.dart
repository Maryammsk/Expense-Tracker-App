import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/services.dart';

class ExpenseController {
  final DatabaseService _db = DatabaseService();

  Future<Response> createExpense(Request request) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final body = jsonDecode(await request.readAsString());

      final expense = Expense(
        id: const Uuid().v4(),
        userId: userId,
        category: body['category'] as String,
        amount: (body['amount'] as num).toDouble(),
        description: body['description'] as String,
        date: DateTime.parse(body['date'] as String),
        createdAt: DateTime.now(),
      );

      await _db.createExpense(expense);

      return Response.ok(
        jsonEncode(expense.toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Invalid request: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> getExpenses(Request request) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final expenses = await _db.getExpensesByUserId(userId);

      return Response.ok(
        jsonEncode(expenses.map((e) => e.toJson()).toList()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to fetch expenses: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> getExpenseById(Request request, String expenseId) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final expense = await _db.getExpenseById(expenseId);
      if (expense == null) {
        return Response.notFound('Expense not found');
      }

      if (expense.userId != userId) {
        return Response(403,
            body: jsonEncode({'error': 'Unauthorized access'}),
            headers: {'Content-Type': 'application/json'});
      }

      return Response.ok(
        jsonEncode(expense.toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to fetch expense: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> updateExpense(Request request, String expenseId) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final expense = await _db.getExpenseById(expenseId);
      if (expense == null) {
        return Response.notFound('Expense not found');
      }

      if (expense.userId != userId) {
        return Response(403,
            body: jsonEncode({'error': 'Unauthorized access'}),
            headers: {'Content-Type': 'application/json'});
      }

      final body = jsonDecode(await request.readAsString());

      final updatedExpense = Expense(
        id: expenseId,
        userId: userId,
        category: body['category'] as String? ?? expense.category,
        amount: body['amount'] != null
            ? (body['amount'] as num).toDouble()
            : expense.amount,
        description: body['description'] as String? ?? expense.description,
        date: body['date'] != null
            ? DateTime.parse(body['date'] as String)
            : expense.date,
        createdAt: expense.createdAt,
      );

      await _db.updateExpense(updatedExpense);

      return Response.ok(
        jsonEncode(updatedExpense.toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to update expense: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> deleteExpense(Request request, String expenseId) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final expense = await _db.getExpenseById(expenseId);
      if (expense == null) {
        return Response.notFound('Expense not found');
      }

      if (expense.userId != userId) {
        return Response(403,
            body: jsonEncode({'error': 'Unauthorized access'}),
            headers: {'Content-Type': 'application/json'});
      }

      await _db.deleteExpense(expenseId);

      return Response.ok(
        jsonEncode({'message': 'Expense deleted successfully'}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to delete expense: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> getSummary(Request request) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final queryParams = request.url.queryParameters;
      final startDate = DateTime.parse(queryParams['startDate'] ?? DateTime.now().toIso8601String());
      final endDate = DateTime.parse(queryParams['endDate'] ?? DateTime.now().toIso8601String());

      final summary = await _db.getSummary(userId, startDate, endDate);

      return Response.ok(
        jsonEncode(summary.toJson()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to fetch summary: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> getExpensesByDateRange(Request request) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final queryParams = request.url.queryParameters;
      final startDate = DateTime.parse(queryParams['startDate'] ?? '');
      final endDate = DateTime.parse(queryParams['endDate'] ?? '');

      final expenses = await _db.getExpensesByDateRange(userId, startDate, endDate);

      return Response.ok(
        jsonEncode(expenses.map((e) => e.toJson()).toList()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to fetch expenses: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }
}
