import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String get baseUrl {
    if (Platform.isAndroid) return 'http://10.0.2.2:5117/api';
    if (Platform.isIOS) return 'http://localhost:5117/api';
    return 'http://192.168.1.100:5117/api';
  }

  static const Duration _timeoutDuration = Duration(seconds: 30);
  static const String _tokenKey = 'auth_token';

  // ===================== Auth Token =====================
  static Future<String?> getAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      print('🔐 Retrieved token: ${token?.substring(0, 20) ?? "null"}...');
      return token;
    } catch (e) {
      print('Error getting auth token: $e');
      return null;
    }
  }

  static Future<void> setAuthToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      print('🔐 Token saved: ${token.substring(0, 20)}...');
    } catch (e) {
      print('Error setting auth token: $e');
    }
  }

  static Future<void> clearAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      print('🔐 Token cleared');
    } catch (e) {
      print('Error clearing auth token: $e');
    }
  }

  // ===================== Test API connection =====================
  static Future<bool> testConnection() async {
    try {
      final token = await getAuthToken();
      print('🔌 TestConnection using token: $token');
      final url = Uri.parse('$baseUrl/ping');
      final response = await http.get(url, headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      });

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Test connection error: $e');
      return false;
    }
  }

  // ===================== Generic Request with Improved Error Handling =====================
  static Future<Map<String, dynamic>> request(
      String endpoint,
      String method, {
        Map<String, dynamic>? body,
        bool requireAuth = true,
        Map<String, String>? headers,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final requestHeaders = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        ...?headers,
      };

      if (requireAuth) {
        final token = await getAuthToken();
        if (token != null && token.isNotEmpty) {
          requestHeaders['Authorization'] = 'Bearer $token';
          print('🔤 Sending request with Authorization header');
        } else {
          print('⚠️ No token found - request may fail');
        }
      }

      print('📡 $method $endpoint');
      if (body != null) {
        print('📤 Request body: $body');
      }

      http.Response response;

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(url, headers: requestHeaders).timeout(_timeoutDuration);
          break;
        case 'POST':
          response = await http.post(url, headers: requestHeaders, body: jsonEncode(body)).timeout(_timeoutDuration);
          break;
        case 'PUT':
          response = await http.put(url, headers: requestHeaders, body: jsonEncode(body)).timeout(_timeoutDuration);
          break;
        case 'DELETE':
          response = await http.delete(url, headers: requestHeaders).timeout(_timeoutDuration);
          break;
        default:
          throw ApiException('Unsupported HTTP method: $method', 0);
      }

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      // ✅ IMPROVED: Handle 500 errors with better error message
      if (response.statusCode == 500) {
        print('❌ Server Error 500');
        print('Response body: ${response.body}');

        // Try to parse error message from response
        try {
          if (response.body.isNotEmpty) {
            // Check if response is JSON
            if (response.body.startsWith('{') || response.body.startsWith('[')) {
              final data = jsonDecode(response.body);
              throw ApiException(
                'Server Error: ${data['message'] ?? data['error'] ?? response.body}',
                500,
              );
            } else {
              // Plain text error
              throw ApiException('Server Error: ${response.body}', 500);
            }
          }
        } catch (e) {
          if (e is ApiException) rethrow;
          print('Could not parse error response: $e');
        }
        throw ApiException('Server Error (500) - Please contact support', 500);
      }

      // Handle 401 Unauthorized
      if (response.statusCode == 401) {
        print('❌ 401 Unauthorized - Token expired or invalid');
        await clearAuthToken();
        throw ApiException('Unauthorized - Please login again', 401);
      }

      // Handle 400 Bad Request
      if (response.statusCode == 400) {
        print('❌ 400 Bad Request');
        try {
          if (response.body.isNotEmpty) {
            if (response.body.startsWith('{')) {
              final data = jsonDecode(response.body);
              throw ApiException(
                'Bad Request: ${data['message'] ?? data['error'] ?? 'Invalid data sent to server'}',
                400,
              );
            }
          }
        } catch (e) {
          if (e is ApiException) rethrow;
        }
        throw ApiException('Bad Request - Invalid data', 400);
      }

      // Handle empty response
      if (response.body.isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
          print('✅ Empty success response');
          return {'success': true};
        }
        throw ApiException('Empty response from server', response.statusCode);
      }

      // ✅ IMPROVED: Better JSON parsing with error handling
      dynamic responseData;
      try {
        responseData = jsonDecode(response.body);
      } catch (e) {
        print('❌ JSON Parse Error: $e');
        print('Raw response: ${response.body}');
        throw ApiException('Invalid response format from server: $e', response.statusCode);
      }

      // Check if response is successful
      if (response.statusCode >= 200 && response.statusCode < 300) {
        print('✅ Success response');
        if (responseData is Map<String, dynamic>) return responseData;
        return {'data': responseData};
      } else {
        // Error response
        print('❌ Error response (${response.statusCode})');
        String errorMessage = 'Error occurred';

        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ??
              responseData['error'] ??
              responseData['title'] ??
              'Unknown error';
        } else if (responseData is String) {
          errorMessage = responseData;
        }

        throw ApiException('$errorMessage (Status: ${response.statusCode})', response.statusCode);
      }
    } on TimeoutException {
      throw ApiException('Request timeout - Server took too long to respond', 0);
    } on SocketException {
      throw ApiException('Network error - Please check your internet connection', 0);
    } on ApiException {
      rethrow;
    } catch (e) {
      print('❌ Unexpected error in request: $e');
      throw ApiException('Unexpected error: $e', 0);
    }
  }

  // ===================== Helper =====================
  static List<dynamic> _extractList(Map<String, dynamic> response) {
    if (response.containsKey('data') && response['data'] is List) {
      return List<dynamic>.from(response['data']);
    }
    return [];
  }

  // ===================== Account =====================
  static Future<Map<String, dynamic>> login(String username, String password) async {
    return await request('/Account/login', 'POST', body: {'UserName': username, 'Password': password}, requireAuth: false);
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    return await request('/Account/register', 'POST', body: data, requireAuth: false);
  }

  // ===================== Address =====================
  static Future<List<dynamic>> getAddresses() async => _extractList(await request('/Address', 'GET'));
  static Future<Map<String, dynamic>> addAddress(Map<String, dynamic> data) async => await request('/Address', 'POST', body: data);
  static Future<Map<String, dynamic>> updateAddress(String id, Map<String, dynamic> data) async => await request('/Address/$id', 'PUT', body: data);
  static Future<Map<String, dynamic>> deleteAddress(String id) async => await request('/Address/$id', 'DELETE');
  static Future<Map<String, dynamic>> setDefaultAddress(String id) async => await request('/Address/$id/set-default', 'POST');

  // ===================== Category =====================
  static Future<List<dynamic>> getCategories() async => _extractList(await request('/Category', 'GET'));
  static Future<Map<String, dynamic>> getCategoryById(String id) async => await request('/Category/$id', 'GET');
  static Future<Map<String, dynamic>> getCategoryByName(String name) async => await request('/Category/$name', 'GET');
  static Future<Map<String, dynamic>> addCategory(Map<String, dynamic> data) async => await request('/Category', 'POST', body: data);
  static Future<Map<String, dynamic>> updateCategory(Map<String, dynamic> data) async => await request('/Category', 'PUT', body: data);
  static Future<Map<String, dynamic>> deleteCategory(String id) async => await request('/Category/$id', 'DELETE');

  // ===================== Commission =====================
  static Future<List<dynamic>> getCommissions() async => _extractList(await request('/Commission', 'GET'));
  static Future<Map<String, dynamic>> addCommission(Map<String, dynamic> data) async => await request('/Commission', 'POST', body: data);
  static Future<List<dynamic>> getSupplierCommission(String supplierId) async => _extractList(await request('/Commission/supplier/$supplierId', 'GET'));
  static Future<List<dynamic>> getMyCommissions() async => _extractList(await request('/Commission/my-commissions', 'GET'));
  static Future<Map<String, dynamic>> getMyCommissionSummary() async => await request('/Commission/my-commissions/summary', 'GET');
  static Future<List<dynamic>> getUnpaidCommissions() async => _extractList(await request('/Commission/unpaid', 'GET'));
  static Future<Map<String, dynamic>> getCommissionById(String id) async => await request('/Commission/$id', 'GET');
  static Future<Map<String, dynamic>> deleteCommission(String id) async => await request('/Commission/$id', 'DELETE');
  static Future<Map<String, dynamic>> payCommission(String id) async => await request('/Commission/$id/pay', 'POST');

  // ===================== CylinderSize =====================
  static Future<List<dynamic>> getCylinderSizes() async => _extractList(await request('/CylinderSize', 'GET'));
  static Future<Map<String, dynamic>> addCylinderSize(Map<String, dynamic> data) async => await request('/CylinderSize', 'POST', body: data);
  static Future<Map<String, dynamic>> getCylinderSizeById(String id) async => await request('/CylinderSize/$id', 'GET');
  static Future<Map<String, dynamic>> deleteCylinderSize(String id) async => await request('/CylinderSize/$id', 'DELETE');

  // ===================== Dashboard =====================
  static Future<Map<String, dynamic>> getCustomerDashboard() async => await request('/Dashboard/customer', 'GET');
  static Future<Map<String, dynamic>> getSupplierDashboard() async => await request('/Dashboard/supplier', 'GET');
  static Future<Map<String, dynamic>> getAdminDashboard() async => await request('/Dashboard/admin', 'GET');
  static Future<Map<String, dynamic>> getSalesReport() async => await request('/Dashboard/sales-report', 'GET');
  static Future<Map<String, dynamic>> getInventoryReport() async => await request('/Dashboard/inventory-report', 'GET');
  static Future<Map<String, dynamic>> getDeliverySummary() async => await request('/Dashboard/delivery-summary', 'GET');

  // ===================== Delivery =====================
  static Future<List<dynamic>> getDeliveries() async => _extractList(await request('/Delivery', 'GET'));
  static Future<Map<String, dynamic>> createDelivery(Map<String, dynamic> data) async => await request('/Delivery', 'POST', body: data);
  static Future<Map<String, dynamic>> getDeliveryById(String id) async => await request('/Delivery/$id', 'GET');
  static Future<List<dynamic>> getDeliveryByStatus(String status) async => _extractList(await request('/Delivery/status/$status', 'GET'));
  static Future<Map<String, dynamic>> updateDelivery(String id, Map<String, dynamic> data) async => await request('/Delivery/$id', 'PUT', body: data);
  static Future<Map<String, dynamic>> deleteDelivery(String id) async => await request('/Delivery/$id', 'DELETE');
  static Future<Map<String, dynamic>> updateDeliveryStatus(String id, String status) async => await request('/Delivery/$id/status', 'PUT', body: {'status': status});
  static Future<Map<String, dynamic>> pickupDelivery(String id) async => await request('/Delivery/$id/pickup', 'PUT');
  static Future<Map<String, dynamic>> getDeliveryByOrder(String orderId) async => await request('/Delivery/order/$orderId', 'GET');

  // ===================== GasCompany =====================
  static Future<List<dynamic>> getGasCompanies() async => _extractList(await request('/GasCompany', 'GET'));
  static Future<Map<String, dynamic>> addGasCompany(Map<String, dynamic> data) async => await request('/GasCompany', 'POST', body: data);
  static Future<Map<String, dynamic>> getGasCompanyById(String id) async => await request('/GasCompany/$id', 'GET');
  static Future<Map<String, dynamic>> updateGasCompany(String id, Map<String, dynamic> data) async => await request('/GasCompany/$id', 'PUT', body: data);
  static Future<Map<String, dynamic>> deleteGasCompany(String id) async => await request('/GasCompany/$id', 'DELETE');

  // ===================== INVENTORY (Supplier Management) =====================
  static Future<List<dynamic>> getInventory() async {
    try {
      print('📦 [API] Getting all inventory');
      return _extractList(await request('/Inventory', 'GET'));
    } catch (e) {
      print('❌ [API] Error getting inventory: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getInventoryById(String id) async {
    try {
      print('📦 [API] Getting inventory by ID: $id');
      return await request('/Inventory/$id', 'GET');
    } catch (e) {
      print('❌ [API] Error getting inventory: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> getSupplierInventory(String supplierId) async {
    try {
      print('📦 [API] Getting supplier inventory for: $supplierId');
      final result = _extractList(await request('/Inventory/supplier/$supplierId', 'GET'));
      print('✅ [API] Got ${result.length} items');
      return result;
    } catch (e) {
      print('❌ [API] Error getting supplier inventory: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> addInventoryItem(Map<String, dynamic> data) async {
    try {
      print('📦 [API] Adding inventory with data: $data');
      final result = await request('/Inventory', 'POST', body: data);
      print('✅ [API] Inventory added successfully');
      return result;
    } on ApiException {
      rethrow;
    } catch (e) {
      print('❌ [API] Error adding inventory: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateInventoryItem(String id, Map<String, dynamic> data) async {
    try {
      print('📦 [API] Updating inventory $id with: $data');
      final result = await request('/Inventory/$id', 'PUT', body: data);
      print('✅ [API] Inventory updated successfully');
      return result;
    } catch (e) {
      print('❌ [API] Error updating inventory: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> deleteInventoryItem(String id) async {
    try {
      print('📦 [API] Deleting inventory: $id');
      final result = await request('/Inventory/$id', 'DELETE');
      print('✅ [API] Inventory deleted successfully');
      return result;
    } catch (e) {
      print('❌ [API] Error deleting inventory: $e');
      rethrow;
    }
  }

  // ===================== PRODUCT (Customer View - Read Only) =====================
  static Future<List<dynamic>> getProducts() async {
    try {
      print('🛒 [API] Getting all products (customer view)');
      final result = _extractList(await request('/Product', 'GET'));
      print('✅ [API] Got ${result.length} products');
      return result;
    } catch (e) {
      print('❌ [API] Error getting products: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getProductById(String id) async {
    try {
      print('🛒 [API] Getting product by ID: $id');
      return await request('/Product/$id', 'GET');
    } catch (e) {
      print('❌ [API] Error getting product: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getProductByName(String name) async {
    try {
      print('🛒 [API] Getting product by name: $name');
      return await request('/Product/$name', 'GET');
    } catch (e) {
      print('❌ [API] Error getting product: $e');
      rethrow;
    }
  }

  // ===================== Notification =====================
  static Future<List<dynamic>> getNotifications() async => _extractList(await request('/Notification', 'GET'));
  static Future<Map<String, dynamic>> createNotification(Map<String, dynamic> data) async => await request('/Notification', 'POST', body: data);
  static Future<Map<String, dynamic>> markNotificationRead(String id) async => await request('/Notification/$id/mark-read', 'POST');
  static Future<Map<String, dynamic>> deleteNotification(String id) async => await request('/Notification/$id', 'DELETE');

  // ===================== Order =====================
  static Future<List<dynamic>> getOrders() async => _extractList(await request('/Order', 'GET'));
  static Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async => await request('/Order', 'POST', body: data);
  static Future<Map<String, dynamic>> getOrderById(String id) async => await request('/Order/$id', 'GET');
  static Future<List<dynamic>> getMyOrders() async => _extractList(await request('/Order/my-orders', 'GET'));

  static Future<List<dynamic>> getSupplierOrders() async {
    try {
      print('📋 Attempting to fetch /Order/supplier-orders');
      final token = await getAuthToken();
      print('🔐 Token available: ${token != null && token.isNotEmpty}');
      return _extractList(await request('/Order/supplier-orders', 'GET'));
    } catch (e) {
      print('❌ Error in getSupplierOrders: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateOrderStatus(String id, String status) async => await request('/Order/$id/status', 'PUT', body: {'status': status});
  static Future<Map<String, dynamic>> deleteOrder(String id) async => await request('/Order/$id', 'DELETE');

  // ===================== Payment =====================
  static Future<List<dynamic>> getPayments() async => _extractList(await request('/Payment', 'GET'));
  static Future<Map<String, dynamic>> createPayment(Map<String, dynamic> data) async => await request('/Payment', 'POST', body: data);
  static Future<Map<String, dynamic>> getPaymentById(String id) async => await request('/Payment/$id', 'GET');
  static Future<List<dynamic>> getPaymentsByStatus(String status) async => _extractList(await request('/Payment/status/$status', 'GET'));
  static Future<Map<String, dynamic>> updatePaymentStatus(String id, String status) async => await request('/Payment/$id/status', 'PUT');
  static Future<Map<String, dynamic>> deletePayment(String id) async => await request('/Payment/$id', 'DELETE');
  static Future<List<dynamic>> getPaymentsByOrder(String orderId) async => _extractList(await request('/Payment/order/$orderId', 'GET'));

  // ===================== Profile =====================
  static Future<Map<String, dynamic>> getUserProfile() async => await request('/Profile', 'GET');

  // ===================== Rider =====================
  static Future<List<dynamic>> getRiders() async => _extractList(await request('/Rider', 'GET'));
  static Future<Map<String, dynamic>> addRider(Map<String, dynamic> data) async => await request('/Rider', 'POST', body: data);
  static Future<Map<String, dynamic>> getRiderById(String id) async => await request('/Rider/$id', 'GET');
  static Future<Map<String, dynamic>> updateRider(String id, Map<String, dynamic> data) async => await request('/Rider/$id', 'PUT', body: data);
  static Future<Map<String, dynamic>> deleteRider(String id) async => await request('/Rider/$id', 'DELETE');
  static Future<List<dynamic>> getAvailableRiders() async => _extractList(await request('/Rider/available', 'GET'));
  static Future<Map<String, dynamic>> updateRiderStatus(String id, Map<String, dynamic> data) async => await request('/Rider/$id/status', 'PUT');
  static Future<Map<String, dynamic>> postRiderLocation(String id, Map<String, dynamic> data) async => await request('/Rider/$id/location', 'POST', body: data);
  static Future<Map<String, dynamic>> allocateRider(Map<String, dynamic> data) async => await request('/Rider/allocate', 'POST', body: data);
  static Future<Map<String, dynamic>> autoAllocateRider(String deliveryId) async => await request('/Rider/auto-allocate/$deliveryId', 'POST');
  static Future<Map<String, dynamic>> getRiderDeliveries(String riderId) async => await request('/Rider/$riderId/deliveries', 'GET');

  // ===================== RiderDashboard =====================
  static Future<Map<String, dynamic>> getRiderDashboard(String riderId) async => await request('/RiderDashboard/$riderId', 'GET');
  static Future<List<dynamic>> getRiderDashboardDeliveries(String riderId, String status) async => _extractList(await request('/RiderDashboard/$riderId/deliveries/status/$status', 'GET'));
  static Future<Map<String, dynamic>> getAllRidersSummary() async => await request('/RiderDashboard/all-riders-summary', 'GET');

  // ===================== RiderPayment =====================
  static Future<List<dynamic>> getRiderPayments() async => _extractList(await request('/RiderPayment', 'GET'));
  static Future<Map<String, dynamic>> addRiderPayment(Map<String, dynamic> data) async => await request('/RiderPayment', 'POST', body: data);
  static Future<Map<String, dynamic>> getRiderPaymentById(String id) async => await request('/RiderPayment/$id', 'GET');
  static Future<Map<String, dynamic>> processRiderPayment(String id) async => await request('/RiderPayment/$id/process', 'PUT');
  static Future<Map<String, dynamic>> deleteRiderPayment(String id) async => await request('/RiderPayment/$id', 'DELETE');
  static Future<List<dynamic>> getRiderPaymentsByRider(String riderId) async => _extractList(await request('/RiderPayment/rider/$riderId', 'GET'));
  static Future<List<dynamic>> getRiderPendingPayments(String riderId) async => _extractList(await request('/RiderPayment/rider/$riderId/pending', 'GET'));
  static Future<Map<String, dynamic>> getRiderPaymentSummary(String riderId) async => await request('/RiderPayment/rider/$riderId/summary', 'GET');
  static Future<List<dynamic>> getRiderPaymentsByDateRange(Map<String, dynamic> data) async => _extractList(await request('/RiderPayment/date-range', 'GET'));

  // ===================== RiderRating =====================
  static Future<List<dynamic>> getRiderRatings() async => _extractList(await request('/RiderRating', 'GET'));
  static Future<Map<String, dynamic>> addRiderRating(Map<String, dynamic> data) async => await request('/RiderRating', 'POST', body: data);
  static Future<Map<String, dynamic>> getRiderRatingById(String id) async => await request('/RiderRating/$id', 'GET');
  static Future<Map<String, dynamic>> deleteRiderRating(String id) async => await request('/RiderRating/$id', 'DELETE');
  static Future<List<dynamic>> getRatingsByRider(String riderId) async => _extractList(await request('/RiderRating/rider/$riderId', 'GET'));
  static Future<Map<String, dynamic>> getRiderAverageRating(String riderId) async => await request('/RiderRating/rider/$riderId/average', 'GET');

  // ===================== Role =====================
  static Future<List<dynamic>> getRoles() async => _extractList(await request('/Role', 'GET'));
  static Future<Map<String, dynamic>> addRole(Map<String, dynamic> data) async => await request('/Role', 'POST', body: data);
  static Future<Map<String, dynamic>> updateRole(Map<String, dynamic> data) async => await request('/Role', 'PUT', body: data);
  static Future<Map<String, dynamic>> deleteRole(String id) async => await request('/Role/$id', 'DELETE');

  // ===================== Supplier =====================
  static Future<List<dynamic>> getSuppliers() async => _extractList(await request('/Supplier', 'GET'));
  static Future<Map<String, dynamic>> addSupplier(Map<String, dynamic> data) async => await request('/Supplier', 'POST', body: data);
  static Future<Map<String, dynamic>> getSupplierById(String id) async => await request('/Supplier/$id', 'GET');
  static Future<Map<String, dynamic>> updateSupplier(String id, Map<String, dynamic> data) async => await request('/Supplier/$id', 'PUT', body: data);
  static Future<Map<String, dynamic>> deleteSupplier(String id) async => await request('/Supplier/$id', 'DELETE');
  static Future<Map<String, dynamic>> setDefaultSupplier(String id) async => await request('/Supplier/$id/set-default', 'POST');

  // ===================== User =====================
  static Future<List<dynamic>> getUsers() async => _extractList(await request('/User', 'GET'));
  static Future<Map<String, dynamic>> getUserById(String id) async => await request('/User/$id', 'GET');
  static Future<Map<String, dynamic>> addUser(Map<String, dynamic> data) async => await request('/User', 'POST', body: data);
  static Future<Map<String, dynamic>> updateUser(String id, Map<String, dynamic> data) async => await request('/User/$id', 'PUT', body: data);
  static Future<Map<String, dynamic>> deleteUser(String id) async => await request('/User/$id', 'DELETE');

  // ===================== WeatherForecast =====================
  static Future<List<dynamic>> getWeatherForecast() async => _extractList(await request('/WeatherForecast', 'GET'));
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}