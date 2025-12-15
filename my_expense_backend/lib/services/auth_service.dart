import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import '../models/models.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  final DatabaseService _db = DatabaseService();
  static const String _secretKey = 'your-secret-key-change-in-production';

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    // Check if user already exists
    final existingUser = await _db.getUserByEmail(email);
    if (existingUser != null) {
      return {
        'success': false,
        'message': 'User with this email already exists',
      };
    }

    try {
      final userId = const Uuid().v4();
      final hashedPassword = _hashPassword(password);
      final now = DateTime.now();

      final user = User(
        id: userId,
        name: name,
        email: email,
        password: hashedPassword,
        phone: phone,
        profilePicture: '',
        createdAt: now,
        updatedAt: now,
      );

      await _db.createUser(user);

      return {
        'success': true,
        'message': 'User registered successfully',
        'userId': userId,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error during registration: $e',
      };
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _db.getUserByEmail(email);
      if (user == null) {
        return {
          'success': false,
          'message': 'User not found',
        };
      }

      if (!_verifyPassword(password, user.password)) {
        return {
          'success': false,
          'message': 'Invalid password',
        };
      }

      final token = _generateToken(user.id);

      return {
        'success': true,
        'message': 'Login successful',
        'token': token,
        'user': user.toJsonSafe(),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error during login: $e',
      };
    }
  }

  String? verifyToken(String token) {
    try {
      final jwt = JWT.verify(token, SecretKey(_secretKey));
      return jwt.payload['userId'] as String?;
    } catch (e) {
      return null;
    }
  }

  String _generateToken(String userId) {
    final jwt = JWT(
      {
        'userId': userId,
        'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'exp':
            (DateTime.now().add(Duration(days: 30)).millisecondsSinceEpoch) ~/
                1000,
      },
    );
    return jwt.sign(SecretKey(_secretKey));
  }

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  bool _verifyPassword(String password, String hash) {
    return _hashPassword(password) == hash;
  }
}
