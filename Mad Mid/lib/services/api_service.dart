import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io' show Platform;

class ApiService {
  // For Android device: Use machine IP address on port 3000
  // For web/desktop: localhost:3000
  static String get baseUrl {
    try {
      if (Platform.isAndroid) {
        return 'http://192.168.100.250:3000/api';
      } else {
        return 'http://localhost:3000/api';
      }
    } catch (e) {
      // Fallback for web where Platform.isAndroid throws
      return 'http://192.168.100.250:3000/api';
    }
  }
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static String? getToken() {
    return _token;
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      print('📝 REGISTER API CALL');
      print('📍 Connecting to: $baseUrl/auth/register');
      print('👤 User: $name ($email)');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
        }),
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        throw 'Connection timeout - Server not responding';
      });
      
      print('✅ Response received: ${response.statusCode}');
      return jsonDecode(response.body);
    } catch (e) {
      print('❌ Register error: $e');
      print('🔗 Make sure server is running at: 192.168.100.250:8080');
      return {'success': false, 'message': 'Connection Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 LOGIN API CALL');
      print('📍 Connecting to: $baseUrl/auth/login');
      print('👤 Email: $email');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        throw 'Connection timeout - Server not responding';
      });
      
      print('✅ Response received: ${response.statusCode}');
      final data = jsonDecode(response.body);
      if (data['success']) {
        setToken(data['token']);
        print('🎉 Login successful!');
      }
      return data;
    } catch (e) {
      print('❌ Login error: $e');
      print('🔗 Make sure server is running at: 192.168.100.250:8080');
      print('📱 Device and PC must be on same WiFi network');
      return {'success': false, 'message': 'Connection Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> createExpense({
    required String category,
    required double amount,
    required String description,
    required DateTime date,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/expenses'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'category': category,
          'amount': amount,
          'description': description,
          'date': date.toIso8601String(),
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': 'Error: $e'};
    }
  }

  static Future<List<dynamic>> getExpenses() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/expenses'),
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );
      return jsonDecode(response.body) ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> getSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final url = '$baseUrl/expenses/summary?startDate=${startDate.toIso8601String()}&endDate=${endDate.toIso8601String()}';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'error': 'Failed to fetch summary: ${response.statusCode}'};
      }
    } catch (e) {
      return {'error': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/profile'),
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {};
    }
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String phone,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/user/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'name': name,
          'phone': phone,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': 'Error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteExpense(String expenseId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/expenses/$expenseId'),
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': 'Error: $e'};
    }
  }
}
