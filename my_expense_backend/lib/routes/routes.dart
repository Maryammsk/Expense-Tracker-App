import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../controllers/controllers.dart';
import '../middleware/middleware.dart';


Router createRouter() {
  final router = Router();
  
  final authController = AuthController();
  final expenseController = ExpenseController();
  final userController = UserController();

  // Public routes
  router.post('/api/auth/register', authController.register);
  router.post('/api/auth/login', authController.login);

  // Protected routes - User
  router.get('/api/user/profile', 
    (request) => userController.getProfile(request).then((r) => r),
  );
  router.put('/api/user/profile', 
    (request) => userController.updateProfile(request).then((r) => r),
  );
  router.delete('/api/user/account', 
    (request) => userController.deleteAccount(request).then((r) => r),
  );

  // Protected routes - Expenses
  router.post('/api/expenses', 
    (request) => expenseController.createExpense(request).then((r) => r),
  );
  router.get('/api/expenses', 
    (request) => expenseController.getExpenses(request).then((r) => r),
  );

  // Analytics (must come before /<id> route to prevent matching)
  router.get('/api/expenses/summary', 
    (request) => expenseController.getSummary(request).then((r) => r),
  );
  router.get('/api/expenses/range', 
    (request) => expenseController.getExpensesByDateRange(request).then((r) => r),
  );

  // Dynamic routes (must come after static routes)
  router.get('/api/expenses/<id>', 
    (request, String id) => expenseController.getExpenseById(request, id).then((r) => r),
  );
  router.put('/api/expenses/<id>', 
    (request, String id) => expenseController.updateExpense(request, id).then((r) => r),
  );
  router.delete('/api/expenses/<id>', 
    (request, String id) => expenseController.deleteExpense(request, id).then((r) => r),
  );

  // Health check
  router.get('/api/health', (request) {
    return Response.ok('{"status":"healthy"}',
        headers: {'Content-Type': 'application/json'});
  });

  return router;
}

Handler createHandler() {
  final router = createRouter();
  
  var handler = const Pipeline()
      .addMiddleware(loggerMiddleware())
      .addMiddleware(corsMiddleware())
      .addMiddleware(authMiddleware())
      .addHandler(router.call);

  return handler;
}