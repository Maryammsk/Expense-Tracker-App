import 'dart:convert';
import 'package:shelf/shelf.dart';
import '../services/auth_service.dart';

class AuthController {
  final AuthService _authService = AuthService();

  Future<Response> register(Request request) async {
    try {
      final body = jsonDecode(await request.readAsString());

      final result = await _authService.register(
        name: body['name'] as String,
        email: body['email'] as String,
        password: body['password'] as String,
        phone: body['phone'] as String,
      );

      if (result['success'] as bool) {
        return Response.ok(
          jsonEncode(result),
          headers: {'Content-Type': 'application/json'},
        );
      } else {
        return Response(400,
            body: jsonEncode(result),
            headers: {'Content-Type': 'application/json'});
      }
    } catch (e) {
      return Response(400,
          body: jsonEncode({'success': false, 'message': 'Invalid request'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> login(Request request) async {
    try {
      final body = jsonDecode(await request.readAsString());

      final result = await _authService.login(
        email: body['email'] as String,
        password: body['password'] as String,
      );

      if (result['success'] as bool) {
        return Response.ok(
          jsonEncode(result),
          headers: {'Content-Type': 'application/json'},
        );
      } else {
        return Response(401,
            body: jsonEncode(result),
            headers: {'Content-Type': 'application/json'});
      }
    } catch (e) {
      return Response(400,
          body: jsonEncode({'success': false, 'message': 'Invalid request'}),
          headers: {'Content-Type': 'application/json'});
    }
  }
}
