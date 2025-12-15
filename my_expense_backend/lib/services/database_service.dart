import 'dart:io';
import 'package:sqlite3/sqlite3.dart';
import '../models/models.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  late Database _db;
  bool _initialized = false;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<void> init() async {
    if (_initialized) return;

    final dbPath = '${Directory.current.path}/expenses.db';
    _db = sqlite3.open(dbPath);
    _createTables();
    _initialized = true;
  }

  void _createTables() {
    // Enable foreign keys
    _db.execute('PRAGMA foreign_keys = ON');

    _db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        phone TEXT NOT NULL,
        profilePicture TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    _db.execute('''
      CREATE TABLE IF NOT EXISTS expenses (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for efficient querying
    _db.execute('CREATE INDEX IF NOT EXISTS idx_expenses_userId ON expenses(userId)');
    _db.execute('CREATE INDEX IF NOT EXISTS idx_expenses_category ON expenses(category)');
    _db.execute('CREATE INDEX IF NOT EXISTS idx_expenses_date ON expenses(date)');
    _db.execute('CREATE INDEX IF NOT EXISTS idx_expenses_userId_date ON expenses(userId, date)');
    _db.execute('CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)');
  }

  // User operations
  Future<User?> getUserById(String id) async {
    final result = _db.select('SELECT * FROM users WHERE id = ?', [id]);
    if (result.isEmpty) return null;
    return _mapRowToUser(result.first);
  }

  Future<User?> getUserByEmail(String email) async {
    final result = _db.select('SELECT * FROM users WHERE email = ?', [email]);
    if (result.isEmpty) return null;
    return _mapRowToUser(result.first);
  }

  Future<void> createUser(User user) async {
    _db.execute(
      '''INSERT INTO users (id, name, email, password, phone, profilePicture, createdAt, updatedAt)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)''',
      [
        user.id,
        user.name,
        user.email,
        user.password,
        user.phone,
        user.profilePicture,
        user.createdAt.toIso8601String(),
        user.updatedAt.toIso8601String(),
      ],
    );
  }

  Future<void> updateUser(User user) async {
    _db.execute(
      '''UPDATE users SET name = ?, phone = ?, profilePicture = ?, updatedAt = ?
         WHERE id = ?''',
      [
        user.name,
        user.phone,
        user.profilePicture,
        user.updatedAt.toIso8601String(),
        user.id,
      ],
    );
  }

  Future<void> deleteUser(String userId) async {
    _db.execute('DELETE FROM expenses WHERE userId = ?', [userId]);
    _db.execute('DELETE FROM users WHERE id = ?', [userId]);
  }

  // Expense operations
  Future<List<Expense>> getExpensesByUserId(String userId) async {
    final result = _db.select(
      'SELECT * FROM expenses WHERE userId = ? ORDER BY date DESC',
      [userId],
    );
    return result.map(_mapRowToExpense).toList();
  }

  Future<List<Expense>> getExpensesByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final result = _db.select(
      '''SELECT * FROM expenses WHERE userId = ? AND date BETWEEN ? AND ?
         ORDER BY date DESC''',
      [userId, startDate.toIso8601String(), endDate.toIso8601String()],
    );
    return result.map(_mapRowToExpense).toList();
  }

  Future<Expense?> getExpenseById(String expenseId) async {
    final result = _db.select(
      'SELECT * FROM expenses WHERE id = ?',
      [expenseId],
    );
    if (result.isEmpty) return null;
    return _mapRowToExpense(result.first);
  }

  Future<void> createExpense(Expense expense) async {
    _db.execute(
      '''INSERT INTO expenses (id, userId, category, amount, description, date, createdAt)
         VALUES (?, ?, ?, ?, ?, ?, ?)''',
      [
        expense.id,
        expense.userId,
        expense.category,
        expense.amount,
        expense.description,
        expense.date.toIso8601String(),
        expense.createdAt.toIso8601String(),
      ],
    );
  }

  Future<void> updateExpense(Expense expense) async {
    _db.execute(
      '''UPDATE expenses SET category = ?, amount = ?, description = ?, date = ?
         WHERE id = ?''',
      [
        expense.category,
        expense.amount,
        expense.description,
        expense.date.toIso8601String(),
        expense.id,
      ],
    );
  }

  Future<void> deleteExpense(String expenseId) async {
    _db.execute('DELETE FROM expenses WHERE id = ?', [expenseId]);
  }

  // Analytics
  Future<ExpenseSummary> getSummary(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final expenses = await getExpensesByDateRange(userId, startDate, endDate);

    if (expenses.isEmpty) {
      return ExpenseSummary(
        userId: userId,
        totalExpense: 0,
        averageExpense: 0,
        maxExpense: 0,
        maxExpenseCategory: 'N/A',
        expenseCount: 0,
        categoryTotal: {},
        startDate: startDate,
        endDate: endDate,
      );
    }

    double totalExpense = 0;
    double maxExpense = 0;
    String maxExpenseCategory = '';
    final categoryTotal = <String, double>{};

    for (final expense in expenses) {
      totalExpense += expense.amount;
      if (expense.amount > maxExpense) {
        maxExpense = expense.amount;
        maxExpenseCategory = expense.category;
      }
      categoryTotal[expense.category] =
          (categoryTotal[expense.category] ?? 0) + expense.amount;
    }

    return ExpenseSummary(
      userId: userId,
      totalExpense: totalExpense,
      averageExpense: totalExpense / expenses.length,
      maxExpense: maxExpense,
      maxExpenseCategory: maxExpenseCategory,
      expenseCount: expenses.length,
      categoryTotal: categoryTotal,
      startDate: startDate,
      endDate: endDate,
    );
  }

  User _mapRowToUser(Row row) {
    return User(
      id: row['id'] as String,
      name: row['name'] as String,
      email: row['email'] as String,
      password: row['password'] as String,
      phone: row['phone'] as String,
      profilePicture: row['profilePicture'] as String? ?? '',
      createdAt: DateTime.parse(row['createdAt'] as String),
      updatedAt: DateTime.parse(row['updatedAt'] as String),
    );
  }

  Expense _mapRowToExpense(Row row) {
    return Expense(
      id: row['id'] as String,
      userId: row['userId'] as String,
      category: row['category'] as String,
      amount: row['amount'] as double,
      description: row['description'] as String,
      date: DateTime.parse(row['date'] as String),
      createdAt: DateTime.parse(row['createdAt'] as String),
    );
  }

  void close() {
    _db.dispose();
  }
}
