import 'package:gass_now_bd_app/controller/customer_controller.dart';
import 'package:gass_now_bd_app/controller/supplier_controller.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class AuthController extends GetxController {
  var isLoggedIn = false.obs;
  var isLoading = false.obs;
  var userType = ''.obs;
  var currentUser = Rx<User?>(null);

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  /// âœ… Check if user is already logged in from SharedPreferences
  void checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final type = prefs.getString('user_type');

      print('🔍 Checking login status...');
      print('📱 Token exists: ${token != null && token.isNotEmpty}');
      print('📱 User type exists: ${type != null && type.isNotEmpty}');

      if (token != null && token.isNotEmpty && type != null && type.isNotEmpty) {
        // âœ… Token and user type both exist
        isLoggedIn.value = true;
        userType.value = type;

        print('✅ User already logged in');
        print('📱 UserType: $type');

        // Save token to API service
        await ApiService.setAuthToken(token);
      } else {
        print('❌ No valid login session found');
        isLoggedIn.value = false;
        userType.value = '';
      }
    } catch (e) {
      print('❌ Error checking login status: $e');
      isLoggedIn.value = false;
      userType.value = '';
    }
  }

  Future<void> login(String username, String password) async {
    try {
      isLoading.value = true;

      print('🔐 Login attempt with username: $username');
      final response = await ApiService.login(username, password);

      print('🔐 Full Login Response: $response');

      // Save auth data to SharedPreferences - ALL REQUIRED FIELDS
      final token = response['token'] ?? '';
      final userTypeFromBackend = response['userType'] ?? 'Customer';
      final userId = response['userID'] ?? '';
      final userName = response['userName'] ?? username;
      final fullName = response['fullName'] ?? '';
      final email = response['email'] ?? '';
      final phone = response['phone'] ?? '';
      final companyName = response['companyName'] ?? '';

      print('🔐 Token saved: ${token.substring(0, 20)}...');
      print('👤 UserType from backend: $userTypeFromBackend');
      print('🆔 User ID: $userId');
      print('👤 UserName: $userName');
      print('👤 Full Name: $fullName');

      // âœ… Save auth token FIRST
      await ApiService.setAuthToken(token);

      // âœ… Save all data to SharedPreferences
      final prefs = await SharedPreferences.getInstance();

      // Critical fields for login detection
      await prefs.setString('auth_token', token);
      await prefs.setString('user_type', userTypeFromBackend.trim());
      await prefs.setString('user_id', userId);

      // User information
      await prefs.setString('user_name', userName);
      await prefs.setString('full_name', fullName.isNotEmpty ? fullName : userName);
      await prefs.setString('email', email);
      await prefs.setString('user_phone', phone);

      // Company name (for suppliers)
      if (companyName.isNotEmpty) {
        await prefs.setString('company_name', companyName);
        print('📱 Company name saved: $companyName');
      }

      print('✅ All login data saved to SharedPreferences');
      print('✅ auth_token: ${token.substring(0, 20)}...');
      print('✅ user_type: ${userTypeFromBackend.trim()}');
      print('✅ user_id: $userId');
      print('✅ full_name: $fullName');

      // Update state
      isLoggedIn.value = true;
      userType.value = userTypeFromBackend.trim();

      print('✅ Login successful - UserType set to: ${userType.value}');

      // Route based on userType
      if (userType.value == 'Supplier') {
        print('🟠 Routing to SUPPLIER dashboard');
        Get.delete<CustomerController>(force: true);
        Get.put(SupplierController());
        Get.offAllNamed('/supplier-home');
      } else if (userType.value == 'Customer') {
        print('🔵 Routing to CUSTOMER dashboard');
        Get.delete<SupplierController>(force: true);
        Get.put(CustomerController());
        Get.offAllNamed('/customer-home');
      } else {
        print('⚠️ Unknown userType: ${userType.value}, defaulting to Customer');
        Get.delete<SupplierController>(force: true);
        Get.put(CustomerController());
        Get.offAllNamed('/customer-home');
      }

      Get.snackbar('Success', 'Login successful!');
    } on ApiException catch (e) {
      print('❌ Login API error: ${e.message}');
      Get.snackbar(
        'Login Failed',
        e.message,
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
        colorText: Get.theme.colorScheme.error,
        duration: Duration(seconds: 5),
      );
    } catch (e) {
      print('❌ Login error: $e');
      Get.snackbar(
        'Error',
        'Login failed: ${e.toString()}',
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
        colorText: Get.theme.colorScheme.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(Map<String, dynamic> userData) async {
    try {
      isLoading.value = true;

      // Validate required fields
      if (userData['userName']?.isEmpty ?? true) {
        throw Exception('Username is required');
      }
      if (userData['password']?.isEmpty ?? true) {
        throw Exception('Password is required');
      }
      if (userData['phone']?.isEmpty ?? true) {
        throw Exception('Phone number is required');
      }

      // Prepare registration data - MATCH BACKEND DTO
      final registerData = {
        'UserName': userData['userName']?.toString().trim(),
        'Name': userData['name']?.toString().trim(),
        'Email': userData['email']!.toString().trim().isEmpty
            ? '${userData['userName']}@gasapp.com'
            : userData['email']?.toString().trim().toLowerCase(),
        'Phone': userData['phone']?.toString().trim(),
        'Password': userData['password']?.toString(),
        'UserType': userData['userType']?.toString() ?? 'Customer',
      };

      // âœ… Add company name for suppliers
      if (userData['userType']?.toString() == 'Supplier' &&
          userData['companyName']?.toString().isNotEmpty == true) {
        registerData['CompanyName'] = userData['companyName']?.toString().trim();
      }

      // Validate password strength
      if ((registerData['Password']?.length ?? 0) < 6) {
        throw Exception('Password must be at least 6 characters long');
      }

      print('🔐 Registration Data being sent: $registerData');
      print('👤 Selected User Type: ${userData['userType']}');

      final response = await ApiService.register(registerData);

      print('✅ Registration response: $response');

      Get.snackbar(
        'Success',
        'Registration successful! Please login with your credentials.',
        backgroundColor: Get.theme.primaryColor.withOpacity(0.1),
        colorText: Get.theme.primaryColor,
        duration: Duration(seconds: 4),
      );

      // Navigate to login screen
      Get.offAllNamed('/login');
    } on ApiException catch (e) {
      print('❌ Registration API error: ${e.message}');
      Get.snackbar(
        'Registration Failed',
        e.message,
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
        colorText: Get.theme.colorScheme.error,
        duration: Duration(seconds: 6),
      );
    } catch (e) {
      print('❌ Registration error: $e');
      Get.snackbar(
        'Registration Failed',
        e.toString().replaceAll('Exception: ', ''),
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
        colorText: Get.theme.colorScheme.error,
        duration: Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      print('🔐 Logging out...');

      // Clear auth token from API service
      await ApiService.clearAuthToken();

      // Clear all SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Reset state
      isLoggedIn.value = false;
      userType.value = '';
      currentUser.value = null;

      print('✅ Logout successful');

      Get.offAllNamed('/login');
      Get.snackbar('Success', 'Logged out successfully');
    } catch (e) {
      print('❌ Error logging out: $e');
      Get.snackbar('Error', 'Failed to logout: $e');
    }
  }

  // Test API connection
  Future<void> testConnection() async {
    try {
      final result = await ApiService.testConnection();
      if (result) {
        Get.snackbar(
          'Connection Test',
          'Connected successfully!',
          backgroundColor: Get.theme.primaryColor.withOpacity(0.1),
          colorText: Get.theme.primaryColor,
          duration: Duration(seconds: 4),
        );
      } else {
        Get.snackbar(
          'Connection Failed',
          'Cannot reach server',
          backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
          colorText: Get.theme.colorScheme.error,
        );
      }
    } catch (e) {
      Get.snackbar('Connection Test Failed', e.toString());
    }
  }
}