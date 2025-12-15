import 'package:shelf/shelf_io.dart' as io;
import 'package:my_expense_backend/routes/routes.dart';
import 'package:my_expense_backend/services/database_service.dart';

void main() async {
  // Initialize database
  final dbService = DatabaseService();
  await dbService.init();
  print('✓ Database initialized');

  // Create handler with all middleware
  final handler = createHandler();

  // Start server on all interfaces on port 3000
  final server = await io.serve(
    handler, 
    '0.0.0.0',  // Listen on all available interfaces
    3000,  // Using port 3000 instead
    shared: true,
  );
  
  print('✓ Server listening on all interfaces at 0.0.0.0:${server.port}');
  print('✓ Connect from device using: http://192.168.100.250:${server.port}/api');
  print('✓ Local access: http://localhost:${server.port}/api');
  print('\n=== Available Endpoints ===');
  print('POST   /api/auth/register          - Register new user');
  print('POST   /api/auth/login             - Login user');
  print('GET    /api/user/profile           - Get user profile (Auth required)');
  print('PUT    /api/user/profile           - Update user profile (Auth required)');
  print('DELETE /api/user/account           - Delete user account (Auth required)');
  print('POST   /api/expenses               - Create expense (Auth required)');
  print('GET    /api/expenses               - Get all expenses (Auth required)');
  print('GET    /api/expenses/<id>          - Get expense by ID (Auth required)');
  print('PUT    /api/expenses/<id>          - Update expense (Auth required)');
  print('DELETE /api/expenses/<id>          - Delete expense (Auth required)');
  print('GET    /api/expenses/summary       - Get expense summary (Auth required)');
  print('GET    /api/expenses/range         - Get expenses by date range (Auth required)');
  print('GET    /api/health                 - Health check');
}
