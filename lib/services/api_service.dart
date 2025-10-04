// services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Configure base URL for different environments
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5117/api';
    } else if (Platform.isIOS) {
      return 'http://localhost:5117/api';
    } else {
      return 'http://192.168.1.100:5117/api';
    }
  }

  static String get currentBaseUrl => baseUrl;

  // Get auth token from shared preferences
  static Future<String?> getAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    } catch (e) {
      print('Error getting auth token: $e');
      return null;
    }
  }

  // Set auth token
  static Future<void> setAuthToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
    } catch (e) {
      print('Error setting auth token: $e');
    }
  }

  // Clear auth token
  static Future<void> clearAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    } catch (e) {
      print('Error clearing auth token: $e');
    }
  }

  // Generic HTTP request method with enhanced error handling
  static Future<Map<String, dynamic>> request(
      String endpoint,
      String method, {
        Map<String, dynamic>? body,
        bool requireAuth = true,
      }) async {
    try {
      final url = Uri.parse('$currentBaseUrl$endpoint');
      print('Making $method request to: $url');
      if (body != null) {
        print('Request body: ${jsonEncode(body)}');
      }

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      if (requireAuth) {
        final token = await getAuthToken();
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      http.Response response;
      const timeoutDuration = Duration(seconds: 30);

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(url, headers: headers).timeout(timeoutDuration);
          break;
        case 'POST':
          response = await http.post(
            url,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(timeoutDuration);
          break;
        case 'PUT':
          response = await http.put(
            url,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(timeoutDuration);
          break;
        case 'DELETE':
          response = await http.delete(url, headers: headers).timeout(timeoutDuration);
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.body.isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          return <String, dynamic>{'success': true};
        } else {
          throw ApiException('Server returned empty response with status ${response.statusCode}', response.statusCode);
        }
      }

      dynamic responseData;
      try {
        responseData = jsonDecode(response.body);
      } catch (e) {
        throw ApiException('Invalid JSON response from server: ${response.body}', response.statusCode);
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (responseData is Map<String, dynamic>) {
          return responseData;
        } else {
          return <String, dynamic>{'data': responseData};
        }
      } else {
        String errorMessage = 'An error occurred';

        if (responseData is Map<String, dynamic>) {
          if (responseData.containsKey('errors')) {
            final errors = responseData['errors'];
            if (errors is Map<String, dynamic>) {
              List<String> validationErrors = [];
              errors.forEach((field, messages) {
                if (messages is List) {
                  validationErrors.add('$field: ${messages.join(', ')}');
                } else {
                  validationErrors.add('$field: $messages');
                }
              });
              errorMessage = 'Validation errors:\n${validationErrors.join('\n')}';
            }
          } else {
            errorMessage = responseData['message']?.toString() ??
                responseData['error']?.toString() ??
                responseData['title']?.toString() ??
                'Validation failed. Please check your input.';
          }
        } else if (responseData is String) {
          errorMessage = responseData;
        }

        throw ApiException(errorMessage, response.statusCode);
      }

    } on SocketException catch (e) {
      throw ApiException(
        'Network error: Cannot connect to server. Please check your internet connection and ensure the API server is running.',
        0,
      );
    } on HttpException catch (e) {
      throw ApiException('HTTP error: ${e.message}', 0);
    } on FormatException catch (e) {
      throw ApiException('Data format error: ${e.message}', 0);
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Unexpected error: ${e.toString()}', 0);
    }
  }

  // Auth APIs
  static Future<Map<String, dynamic>> login(String email, String password) async {
    return await request('/Account/login', 'POST', body: {
      'UserName': email, // <-- FIX 1: Changed 'Email' to 'UserName'
      'Password': password,
    }, requireAuth: false);
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final Map<String, dynamic> apiUserData = {
      'UserName': userData['fullName'] ?? userData['email'],
      'Email': userData['email'],
      'Password': userData['password'],
      'Phone': userData['phone'],
      'UserType': userData['userType'] ?? 'Customer',
      'FullName': userData['fullName'],
    };
    apiUserData.removeWhere((key, value) => value == null);
    return await request('/Account/register', 'POST',
        body: apiUserData, requireAuth: false);
  }

  // Product/Gas APIs
  static Future<List<dynamic>> getProducts() async {
    try {
      final response = await request('/Product', 'GET');
      if (response.containsKey('data') && response['data'] is List) {
        return List<dynamic>.from(response['data']);
      } else if (response is List) {
        return List<dynamic>.from(response as Iterable);
      } else if (response.containsKey('products') && response['products'] is List) {
        return List<dynamic>.from(response['products']);
      } else {
        return <dynamic>[];
      }
    } catch (e) {
      print('Error getting products: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> getCategories() async {
    try {
      final response = await request('/Category', 'GET');
      if (response.containsKey('data') && response['data'] is List) {
        return List<dynamic>.from(response['data']);
      } else if (response is List) {
        return List<dynamic>.from(response as Iterable);
      } else if (response.containsKey('categories') && response['categories'] is List) {
        return List<dynamic>.from(response['categories']);
      } else {
        return <dynamic>[];
      }
    } catch (e) {
      print('Error getting categories: $e');
      rethrow;
    }
  }

  // User APIs
  static Future<Map<String, dynamic>> getUserProfile() async {
    return await request('/User', 'GET');
  }

  // Order APIs
  static Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    return await request('/Order', 'POST', body: orderData);
  }

  static Future<List<dynamic>> getOrders() async {
    try {
      // FIX 2: Changed '/Order' to '/Orders'
      final response = await request('/Orders', 'GET');
      if (response.containsKey('data') && response['data'] is List) {
        return List<dynamic>.from(response['data']);
      } else if (response is List) {
        return List<dynamic>.from(response as Iterable);
      } else if (response.containsKey('orders') && response['orders'] is List) {
        return List<dynamic>.from(response['orders']);
      } else {
        return <dynamic>[];
      }
    } catch (e) {
      print('Error getting orders: $e');
      rethrow;
    }
  }

  // Test connection
  static Future<ConnectionTestResult> testConnection() async {
    final String testUrl = '$currentBaseUrl/health';
    try {
      final response = await http.get(
        Uri.parse(testUrl),
        headers: {'Accept': 'application/json'},
      ).timeout(Duration(seconds: 10));
      return ConnectionTestResult(
        success: true,
        message: 'Connection successful. Status: ${response.statusCode}',
        statusCode: response.statusCode,
        url: testUrl,
      );
    } on SocketException catch (e) {
      return ConnectionTestResult(
        success: false,
        message: 'Connection failed: Cannot reach server at $testUrl',
        statusCode: 0,
        url: testUrl,
        error: e.toString(),
      );
    } catch (e) {
      return ConnectionTestResult(
        success: false,
        message: 'Connection test failed: ${e.toString()}',
        statusCode: 0,
        url: testUrl,
        error: e.toString(),
      );
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() {
    return 'ApiException: $message (Status: $statusCode)';
  }
}

class ConnectionTestResult {
  final bool success;
  final String message;
  final int statusCode;
  final String url;
  final String? error;
  ConnectionTestResult({
    required this.success,
    required this.message,
    required this.statusCode,
    required this.url,
    this.error,
  });
  @override
  String toString() {
    return 'ConnectionTestResult: $message';
  }
}