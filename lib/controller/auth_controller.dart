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

  void checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final type = prefs.getString('user_type');

    if (token != null && type != null) {
      isLoggedIn.value = true;
      userType.value = type;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;

      final response = await ApiService.login(email, password);

      // Save auth data
      await ApiService.setAuthToken(response['token'] ?? '');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_type', response['userType'] ?? 'Customer');
      await prefs.setString('user_id', response['userID'] ?? '');

      // Update state
      isLoggedIn.value = true;
      userType.value = response['userType'] ?? 'Customer';

      // Navigate based on user type
      if (userType.value == 'Customer') {
        Get.offAllNamed('/customer-home');
      } else if (userType.value == 'Supplier') {
        Get.offAllNamed('/supplier-home');
      }

      Get.snackbar('Success', 'Login successful!');
    } on ApiException catch (e) {
      Get.snackbar(
        'Login Failed',
        e.message,
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
        colorText: Get.theme.colorScheme.error,
        duration: Duration(seconds: 5),
      );
    } catch (e) {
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
      if (userData['fullName']?.isEmpty ?? true) {
        throw Exception('Full name is required');
      }
      if (userData['email']?.isEmpty ?? true) {
        throw Exception('Email is required');
      }
      if (userData['password']?.isEmpty ?? true) {
        throw Exception('Password is required');
      }
      if (userData['phone']?.isEmpty ?? true) {
        throw Exception('Phone number is required');
      }

      // Ensure we have all required fields with proper validation
      final registerData = {
        'fullName': userData['fullName']?.toString().trim(),
        'email': userData['email']?.toString().trim().toLowerCase(),
        'phone': userData['phone']?.toString().trim(),
        'password': userData['password']?.toString(),
        'userType': userData['userType']?.toString() ?? 'Customer',
      };

      // Validate email format
      if (!GetUtils.isEmail(registerData['email'] ?? '')) {
        throw Exception('Please enter a valid email address');
      }

      // Validate password strength
      if ((registerData['password']?.length ?? 0) < 6) {
        throw Exception('Password must be at least 6 characters long');
      }

      print('Attempting registration with data: ${registerData.keys.toList()}');

      final response = await ApiService.register(registerData);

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
      print('Registration API error: ${e.message}');
      Get.snackbar(
        'Registration Failed',
        e.message,
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
        colorText: Get.theme.colorScheme.error,
        duration: Duration(seconds: 6),
      );
    } catch (e) {
      print('Registration error: $e');
      Get.snackbar(
        'Registration Failed',
        e.toString(),
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.1),
        colorText: Get.theme.colorScheme.error,
        duration: Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await ApiService.clearAuthToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    isLoggedIn.value = false;
    userType.value = '';
    currentUser.value = null;

    Get.offAllNamed('/login');
    Get.snackbar('Success', 'Logged out successfully');
  }

  // Test API connection
  Future<void> testConnection() async {
    try {
      final result = await ApiService.testConnection();
      Get.snackbar(
        result.success ? 'Connection Test' : 'Connection Failed',
        result.message,
        backgroundColor: result.success
            ? Get.theme.primaryColor.withOpacity(0.1)
            : Get.theme.colorScheme.error.withOpacity(0.1),
        colorText: result.success
            ? Get.theme.primaryColor
            : Get.theme.colorScheme.error,
        duration: Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar('Connection Test Failed', e.toString());
    }
  }
}