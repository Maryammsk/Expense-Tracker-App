import 'package:shelf/shelf.dart';
import '../services/auth_service.dart';

Middleware authMiddleware() {
  return (innerHandler) {
    return (request) async {
      final path = request.url.toString();
      
      // Allow public routes - check if path contains auth or health
      if (path.contains('/auth/') || path.contains('/health')) {
        return innerHandler(request);
      }

      final authHeader = request.headers['authorization'];

      if (authHeader == null || !authHeader.startsWith('Bearer ')) {
        return Response.unauthorized('Missing or invalid authorization header');
      }

      final token = authHeader.substring(7);
      final authService = AuthService();
      final userId = authService.verifyToken(token);

      if (userId == null) {
        return Response.unauthorized('Invalid or expired token');
      }

      final updatedRequest = request.change(context: {
        'userId': userId,
      });

      return innerHandler(updatedRequest);
    };
  };
}

Middleware corsMiddleware() {
  return (innerHandler) {
    return (request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok(
          null,
          headers: {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
            'Access-Control-Allow-Headers':
                'Content-Type, Authorization, x-api-key',
          },
        );
      }

      final response = await innerHandler(request);
      return response.change(headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
        'Access-Control-Allow-Headers':
            'Content-Type, Authorization, x-api-key',
      });
    };
  };
}

Middleware loggerMiddleware() {
  return (innerHandler) {
    return (request) async {
      print('${DateTime.now()}: ${request.method} ${request.url}');
      final response = await innerHandler(request);
      print('${DateTime.now()}: Response Status ${response.statusCode}');
      return response;
    };
  };
}
