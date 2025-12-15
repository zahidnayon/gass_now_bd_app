import 'package:gass_now_bd_app/models/user_profile_model.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class ProfileController extends GetxController {
  var isLoading = false.obs;
  var profile = Rx<UserProfile?>(null);
  var addresses = <AddressModel>[].obs;
  var stats = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
    // Initialize stats locally
    stats.value = {
      'totalOrders': 0,
      'totalSpent': 0.0,
      'pendingOrders': 0,
      'totalProducts': 0,
    };
  }

  /// Load profile with enhanced fallback and company data fetching
  Future<void> loadProfile() async {
    try {
      isLoading.value = true;

      try {
        // Try to get profile from API
        final response = await ApiService.getUserProfile();

        // Check if response is a valid map (not a string)
        if (response is Map<String, dynamic> && response.isNotEmpty) {
          // Check if it looks like a profile object (has userID field)
          if (response.containsKey('userID') && response['userID'] != null) {
            profile.value = UserProfile.fromJson(response);
            addresses.value = profile.value?.addresses ?? [];
            print('✅ Profile loaded successfully from API');
            return;
          }
        }
      } catch (e) {
        print('⚠️ API Profile endpoint failed: $e');
        print('📱 Falling back to SharedPreferences data...');
      }

      // Fallback: Build profile from SharedPreferences (login data)
      await _buildProfileFromPreferences();

    } catch (e) {
      print('❌ Error loading profile: $e');
      // Still try preferences as last resort
      await _buildProfileFromPreferences();
    } finally {
      isLoading.value = false;
    }
  }

  /// Build profile from SharedPreferences and fetch company data if supplier
  Future<void> _buildProfileFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final userID = prefs.getString('user_id') ?? '';
      final fullName = prefs.getString('full_name') ?? '';
      final email = prefs.getString('email') ?? '';
      final phone = prefs.getString('user_phone') ?? '';
      final userType = prefs.getString('user_type') ?? 'Customer';

      // Only fetch company name for SUPPLIERS, not customers
      var companyName = prefs.getString('company_name');

      if (userType == 'Supplier' && (companyName == null || companyName.isEmpty)) {
        companyName = await _fetchSupplierCompanyName(userID);
        if (companyName != null && companyName.isNotEmpty) {
          await prefs.setString('company_name', companyName);
          print('📱 Company name fetched and saved: $companyName');
        }
      }

      // Create profile from preferences
      final userProfile = UserProfile(
        userID: userID,
        fullName: fullName,
        email: email,
        phone: phone,
        userType: userType,
        createdAt: DateTime.now(),
        companyName: companyName,
        licenseNumber: prefs.getString('license_number'),
        totalEarnings: double.tryParse(
          prefs.getString('total_earnings') ?? '0',
        ) ??
            0.0,
        loyaltyPoints: int.tryParse(
          prefs.getString('loyalty_points') ?? '0',
        ) ??
            0,
        addresses: [],
      );

      profile.value = userProfile;
      addresses.value = [];

      print('✅ Profile loaded from SharedPreferences');
      print('📱 UserID: $userID');
      print('📱 Full Name: $fullName');
      print('📱 User Type: $userType');
      if (userType == 'Supplier') {
        print('📱 Company: $companyName');
      }
    } catch (e) {
      print('❌ Error building profile from preferences: $e');
    }
  }

  /// Fetch company name from supplier endpoint (SUPPLIER ONLY)
  /// This gets the supplier's company information from the database
  Future<String?> _fetchSupplierCompanyName(String userID) async {
    try {
      if (userID.isEmpty) {
        print('⚠️ User ID is empty, cannot fetch supplier info');
        return null;
      }

      print('🔍 Fetching supplier company name for ID: $userID');

      // Try to get supplier info from the database
      try {
        final supplierData = await ApiService.getSupplierById(userID);

        if (supplierData is Map<String, dynamic>) {
          final companyName = supplierData['companyName'] ??
              supplierData['name'] ??
              supplierData['businessName'];

          if (companyName != null && companyName.toString().isNotEmpty) {
            print('✅ Supplier company name fetched: $companyName');
            return companyName.toString();
          }
        }
      } catch (e) {
        print('⚠️ Supplier endpoint not available: $e');
      }

      print('⚠️ No company name found in database');
      return null;
    } catch (e) {
      print('❌ Error fetching supplier company name: $e');
      return null;
    }
  }

  /// Update user profile using /api/User endpoint
  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;

      if (profile.value == null) {
        Get.snackbar('Error', 'Profile not loaded');
        return;
      }

      print('📝 Updating profile with data: $data');

      // âœ… FIXED: Match backend field names (PascalCase)
      final updateData = {
        if (data.containsKey('fullName')) 'FullName': data['fullName'],
        if (data.containsKey('email')) 'Email': data['email'],
        if (data.containsKey('phone')) 'Phone': data['phone'],
        if (data.containsKey('companyName')) 'CompanyName': data['companyName'],
      };

      print('📝 Sending update data: $updateData');

      // Use PUT /api/User/{id} endpoint
      await ApiService.updateUser(profile.value!.userID, updateData);

      // Update local preferences
      final prefs = await SharedPreferences.getInstance();
      if (data.containsKey('fullName')) {
        await prefs.setString('full_name', data['fullName']);
        print('📱 Stored full_name: ${data['fullName']}');
      }
      if (data.containsKey('email')) {
        await prefs.setString('email', data['email']);
      }
      if (data.containsKey('phone')) {
        await prefs.setString('user_phone', data['phone']);
      }
      if (data.containsKey('companyName')) {
        await prefs.setString('company_name', data['companyName']);
      }

      Get.snackbar('Success', 'Profile updated successfully');
      await loadProfile(); // Reload profile

    } on ApiException catch (e) {
      print('❌ API Error updating profile: $e');
      Get.snackbar('Error', 'Failed to update profile: ${e.message}');
    } catch (e) {
      print('❌ Error updating profile: $e');
      Get.snackbar('Error', 'Failed to update profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Change password using /api/Profile endpoint
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      isLoading.value = true;

      print('🔐 Attempting to change password');

      // âœ… FIXED: Match backend field names (PascalCase)
      await ApiService.request('/Profile/change-password', 'POST', body: {
        'CurrentPassword': currentPassword,
        'NewPassword': newPassword,
        'ConfirmPassword': newPassword,
      });

      Get.snackbar(
        'Success',
        'Password changed successfully',
        backgroundColor: Get.theme.primaryColor.withOpacity(0.1),
        colorText: Get.theme.primaryColor,
        duration: Duration(seconds: 2),
      );
      Get.back();

    } on ApiException catch (e) {
      print('❌ API Error changing password: $e');
      Get.snackbar('Error', 'Failed to change password: ${e.message}');
    } catch (e) {
      print('❌ Error changing password: $e');
      Get.snackbar('Error', 'Failed to change password: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Add delivery address using /api/Address endpoint
  Future<void> addAddress(Map<String, dynamic> addressData) async {
    try {
      isLoading.value = true;

      print('📍 Adding address with data: $addressData');

      // âœ… FIXED: Match backend field names (PascalCase)
      final formattedData = {
        'AddressLine': addressData['addressLine'] ?? addressData['address'] ?? '',
        'City': addressData['city'] ?? '',
        'PostalCode': addressData['postalCode'] ?? addressData['postal'] ?? '',
        'IsDefault': addressData['isDefault'] ?? false,
      };

      print('📍 Sending formatted address data: $formattedData');

      await ApiService.addAddress(formattedData);

      Get.snackbar(
        'Success',
        'Address added successfully',
        backgroundColor: Get.theme.primaryColor.withOpacity(0.1),
        colorText: Get.theme.primaryColor,
        duration: Duration(seconds: 2),
      );
      await loadProfile(); // Reload to get new addresses
      Get.back();

    } on ApiException catch (e) {
      print('❌ API Error adding address: $e');
      Get.snackbar('Error', 'Failed to add address: ${e.message}');
    } catch (e) {
      print('❌ Error adding address: $e');
      Get.snackbar('Error', 'Failed to add address: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Update existing address using /api/Address/{id} endpoint
  Future<void> updateAddress(
      String addressId, Map<String, dynamic> addressData) async {
    try {
      isLoading.value = true;

      print('📍 Updating address $addressId with data: $addressData');

      // âœ… FIXED: Match backend field names (PascalCase)
      final formattedData = {
        'AddressLine': addressData['addressLine'] ?? addressData['address'] ?? '',
        'City': addressData['city'] ?? '',
        'PostalCode': addressData['postalCode'] ?? addressData['postal'] ?? '',
        'IsDefault': addressData['isDefault'] ?? false,
      };

      print('📍 Sending formatted address data: $formattedData');

      await ApiService.updateAddress(addressId, formattedData);

      Get.snackbar(
        'Success',
        'Address updated successfully',
        backgroundColor: Get.theme.primaryColor.withOpacity(0.1),
        colorText: Get.theme.primaryColor,
        duration: Duration(seconds: 2),
      );
      await loadProfile(); // Reload to get updated addresses
      Get.back();

    } on ApiException catch (e) {
      print('❌ API Error updating address: $e');
      Get.snackbar('Error', 'Failed to update address: ${e.message}');
    } catch (e) {
      print('❌ Error updating address: $e');
      Get.snackbar('Error', 'Failed to update address: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Delete address using /api/Address/{id} endpoint
  Future<void> deleteAddress(String addressId) async {
    try {
      print('📍 Deleting address: $addressId');

      await ApiService.deleteAddress(addressId);

      Get.snackbar(
        'Success',
        'Address deleted successfully',
        backgroundColor: Get.theme.primaryColor.withOpacity(0.1),
        colorText: Get.theme.primaryColor,
        duration: Duration(seconds: 2),
      );
      await loadProfile(); // Reload to get updated addresses

    } on ApiException catch (e) {
      print('❌ API Error deleting address: $e');
      Get.snackbar('Error', 'Failed to delete address: ${e.message}');
    } catch (e) {
      print('❌ Error deleting address: $e');
      Get.snackbar('Error', 'Failed to delete address: $e');
    }
  }

  /// Load stats from dashboard endpoint if needed
  Future<void> loadStats() async {
    try {
      print('ℹ️ Stats remain locally initialized');
    } catch (e) {
      print('ℹ️ Stats endpoint not available: $e');
    }
  }

  /// Get default address
  AddressModel? get defaultAddress {
    return addresses.firstWhereOrNull((addr) => addr.isDefault);
  }

  /// Get address count
  int get addressCount => addresses.length;

  /// Check if profile is loaded
  bool get isProfileLoaded => profile.value != null;

  /// Check if supplier
  bool get isSupplier => profile.value?.userType == 'Supplier';

  /// Check if customer
  bool get isCustomer => profile.value?.userType == 'Customer';
}