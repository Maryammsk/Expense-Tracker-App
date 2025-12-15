import 'dart:convert';
import 'package:shelf/shelf.dart';
import '../models/models.dart';
import '../services/services.dart';

class UserController {
  final DatabaseService _db = DatabaseService();

  Future<Response> getProfile(Request request) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final user = await _db.getUserById(userId);
      if (user == null) {
        return Response.notFound('User not found');
      }

      return Response.ok(
        jsonEncode(user.toJsonSafe()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to fetch profile: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> updateProfile(Request request) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      final user = await _db.getUserById(userId);
      if (user == null) {
        return Response.notFound('User not found');
      }

      final body = jsonDecode(await request.readAsString());

      final updatedUser = User(
        id: user.id,
        name: body['name'] as String? ?? user.name,
        email: user.email,
        password: user.password,
        phone: body['phone'] as String? ?? user.phone,
        profilePicture: body['profilePicture'] as String? ?? user.profilePicture,
        createdAt: user.createdAt,
        updatedAt: DateTime.now(),
      );

      await _db.updateUser(updatedUser);

      return Response.ok(
        jsonEncode(updatedUser.toJsonSafe()),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to update profile: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> deleteAccount(Request request) async {
    try {
      final userId = request.context['userId'] as String?;
      if (userId == null) {
        return Response.unauthorized('User not authenticated');
      }

      await _db.deleteUser(userId);

      return Response.ok(
        jsonEncode({'message': 'Account deleted successfully'}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response(400,
          body: jsonEncode({'error': 'Failed to delete account: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }
}
