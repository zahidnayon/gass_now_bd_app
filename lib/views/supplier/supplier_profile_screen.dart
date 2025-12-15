import 'package:flutter/material.dart';
import 'package:gass_now_bd_app/controller/profile_controller.dart';
import 'package:gass_now_bd_app/models/user_profile_model.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../controller/auth_controller.dart';

class SupplierProfileScreen extends StatefulWidget {
  @override
  State<SupplierProfileScreen> createState() => _SupplierProfileScreenState();
}

class _SupplierProfileScreenState extends State<SupplierProfileScreen> {
  final ProfileController profileController = Get.put(ProfileController());
  final AuthController authController = Get.find<AuthController>();

  // ✅ Username and other profile info
  String userName = '';
  String fullName = '';
  String companyName = '';
  String companyNameFromPrefs = '';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // ✅ Load username from SharedPreferences
  Future<void> _loadUserInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get username (what user registered with)
      String? username = prefs.getString('user_name');

      // Get full name
      String? fullname = prefs.getString('full_name');

      // ✅ Get company name from SharedPreferences
      String? company = prefs.getString('company_name');

      if (mounted) {
        setState(() {
          userName = username ?? 'N/A';
          fullName = fullname ?? 'N/A';
          companyNameFromPrefs = company ?? ''; // Store from prefs
          companyName = company ?? ''; // Fallback - will be overridden by profile data
        });
      }

      print('👤 Loaded from SharedPreferences:');
      print('   Username: $userName');
      print('   Full Name: $fullName');
      print('   Company (from prefs): $companyNameFromPrefs');
    } catch (e) {
      print('❌ Error loading user info: $e');
    }
  }

  Future<void> _loadProfileData() async {
    await _loadUserInfo();
    await profileController.loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Business Profile'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () => _showEditProfileDialog(),
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: Obx(() {
        if (profileController.isLoading.value &&
            profileController.profile.value == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.orange),
                SizedBox(height: 16),
                Text('Loading profile...'),
              ],
            ),
          );
        }

        final profile = profileController.profile.value;
        if (profile == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No profile data available'),
                SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _loadProfileData(),
                  icon: Icon(Icons.refresh),
                  label: Text('Reload'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _loadProfileData(),
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Shop Header
                _buildShopHeader(profile),

                SizedBox(height: 20),

                // ✅ Account Details (Username, Full Name, Company, Account Type)
                _buildAccountDetails(profile),

                SizedBox(height: 16),

                // Contact Information
                _buildContactInformation(profile),

                SizedBox(height: 16),

                // Business Address
                _buildBusinessAddress(profile),

                SizedBox(height: 16),

                // Account Settings
                _buildAccountSettings(),

                SizedBox(height: 32),
              ],
            ),
          ),
        );
      }),
    );
  }

  /// Shop header with shop name and owner info
  Widget _buildShopHeader(UserProfile profile) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange, Colors.orange.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          // Shop Logo/Icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.store,
                size: 50,
                color: Colors.orange,
              ),
            ),
          ),

          SizedBox(height: 16),

          // Shop Name - Use company name from prefs first, then profile
          Text(
            companyNameFromPrefs.isNotEmpty
                ? companyNameFromPrefs
                : (profile.companyName?.isNotEmpty == true
                ? profile.companyName!
                : 'Your Shop'),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          SizedBox(height: 8),

          // Owner Name
          Text(
            fullName.isNotEmpty && fullName != 'N/A'
                ? fullName
                : (profile.fullName.isNotEmpty ? profile.fullName : 'Owner'),
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),

          SizedBox(height: 12),

          // Member Since Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_today, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Text(
                  'Member since ${_formatDate(profile.createdAt)}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ UPDATED: Account Details Section with Username, Full Name, Company Name, and Account Type
  Widget _buildAccountDetails(UserProfile profile) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Account Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          Divider(height: 1, indent: 0, endIndent: 0),

          // ✅ Username Field
          _buildInfoTile(
            Icons.account_circle,
            'User Name',
            userName.isNotEmpty ? userName : 'N/A',
            Colors.blue,
          ),
          Divider(height: 1, indent: 56),

          // Full Name
          _buildInfoTile(
            Icons.person,
            'Full Name',
            fullName.isNotEmpty ? fullName : (profile.fullName.isNotEmpty ? profile.fullName : 'N/A'),
            Colors.purple,
          ),
          Divider(height: 1, indent: 56),

          // Company Name - Use from prefs first
          _buildInfoTile(
            Icons.business,
            'Company Name',
            companyNameFromPrefs.isNotEmpty
                ? companyNameFromPrefs
                : (profile.companyName?.isNotEmpty == true ? profile.companyName! : 'N/A'),
            Colors.orange,
          ),
          Divider(height: 1, indent: 56),

          // ✅ Account Type Field
          _buildInfoTile(
            Icons.verified_user,
            'Account Type',
            profile.userType.isNotEmpty ? profile.userType : 'N/A',
            Colors.teal,
          ),
        ],
      ),
    );
  }

  /// Contact Information Section
  Widget _buildContactInformation(UserProfile profile) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Contact Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          Divider(height: 1, indent: 0, endIndent: 0),

          // Email
          _buildInfoTile(
            Icons.email,
            'Email',
            profile.email.isNotEmpty ? profile.email : 'Not provided',
            Colors.red,
          ),
          Divider(height: 1, indent: 56),

          // Phone
          _buildInfoTile(
            Icons.phone,
            'Phone Number',
            profile.phone.isNotEmpty ? profile.phone : 'Not provided',
            Colors.green,
          ),
        ],
      ),
    );
  }

  /// Business Address Section
  Widget _buildBusinessAddress(UserProfile profile) {
    final address = profile.addresses.isNotEmpty
        ? profile.addresses.firstWhere(
          (addr) => addr.isDefault,
      orElse: () => profile.addresses.first,
    )
        : null;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Business Address',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          Divider(height: 1),

          if (address != null) ...[
            _buildInfoTile(
              Icons.location_on,
              'Street Address',
              address.addressLine.isNotEmpty
                  ? address.addressLine
                  : 'Not provided',
              Colors.blue,
            ),
            Divider(height: 1, indent: 56),

            _buildInfoTile(
              Icons.location_city,
              'City',
              address.city?.isNotEmpty == true ? address.city! : 'Not provided',
              Colors.teal,
            ),
            Divider(height: 1, indent: 56),

            _buildInfoTile(
              Icons.mail,
              'Postal Code',
              address.postalCode?.isNotEmpty == true
                  ? address.postalCode!
                  : 'Not provided',
              Colors.indigo,
            ),
          ] else ...[
            Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.location_off,
                      size: 48,
                      color: Colors.grey[300],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No address added',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Account Settings Section
  Widget _buildAccountSettings() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Account Settings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
          ),
          Divider(height: 1),

          ListTile(
            leading: Icon(Icons.lock, color: Colors.orange),
            title: Text('Change Password'),
            trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
            onTap: () => _showChangePasswordDialog(),
          ),
          Divider(height: 1),

          ListTile(
            leading: Icon(Icons.inventory_2, color: Colors.blue),
            title: Text('Manage Inventory'),
            trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
            onTap: () => Get.toNamed('/inventory'),
          ),
          Divider(height: 1),

          ListTile(
            leading: Icon(Icons.receipt_long, color: Colors.green),
            title: Text('View Orders'),
            trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
            onTap: () => Get.toNamed('/supplier-orders'),
          ),
          Divider(height: 1),

          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text(
              'Logout',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
            ),
            trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
            onTap: () => _confirmLogout(),
          ),
        ],
      ),
    );
  }

  /// ✅ UPDATED: Reusable Info Tile with Account Type Badge Support
  Widget _buildInfoTile(
      IconData icon,
      String label,
      String value,
      Color color,
      {bool isAccountType = false}
      ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 6),
                if (isAccountType)
                // Account Type with Badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  )
                else
                // Regular Text Value
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[800],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Edit Profile Dialog
  void _showEditProfileDialog() {
    final profile = profileController.profile.value;
    if (profile == null) return;

    final usernameController = TextEditingController(text: userName);
    final shopNameController = TextEditingController(
      text: companyName.isNotEmpty ? companyName : (profile.companyName ?? ''),
    );
    final ownerNameController = TextEditingController(
      text: fullName.isNotEmpty ? fullName : profile.fullName,
    );
    final emailController = TextEditingController(text: profile.email);
    final phoneController = TextEditingController(text: profile.phone);
    final streetController = TextEditingController(
      text: profile.addresses.isNotEmpty
          ? profile.addresses.first.addressLine
          : '',
    );
    final cityController = TextEditingController(
      text: profile.addresses.isNotEmpty ? profile.addresses.first.city ?? '' : '',
    );
    final postalCodeController = TextEditingController(
      text: profile.addresses.isNotEmpty
          ? profile.addresses.first.postalCode ?? ''
          : '',
    );

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.edit, color: Colors.orange),
            SizedBox(width: 12),
            Text('Edit Profile'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Account Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 12),

              // Username - Read Only
              TextField(
                controller: usernameController,
                enabled: false,
                decoration: InputDecoration(
                  labelText: 'User Name',
                  prefixIcon: Icon(Icons.account_circle, color: Colors.orange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                  helperText: 'Username cannot be changed',
                ),
              ),
              SizedBox(height: 16),

              Divider(),
              SizedBox(height: 12),

              Text(
                'Business Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 12),

              TextField(
                controller: shopNameController,
                decoration: InputDecoration(
                  labelText: 'Company Name',
                  prefixIcon: Icon(Icons.business, color: Colors.orange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              SizedBox(height: 16),

              Divider(),
              SizedBox(height: 12),

              Text(
                'Personal Information',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 12),

              TextField(
                controller: ownerNameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person, color: Colors.orange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              SizedBox(height: 16),

              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email, color: Colors.orange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 16),

              TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone, color: Colors.orange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 16),

              Divider(),
              SizedBox(height: 12),

              Text(
                'Business Address',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 12),

              TextField(
                controller: streetController,
                decoration: InputDecoration(
                  labelText: 'Street Address',
                  prefixIcon: Icon(Icons.location_on, color: Colors.orange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              SizedBox(height: 12),

              TextField(
                controller: cityController,
                decoration: InputDecoration(
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_city, color: Colors.orange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              SizedBox(height: 12),

              TextField(
                controller: postalCodeController,
                decoration: InputDecoration(
                  labelText: 'Postal Code',
                  prefixIcon: Icon(Icons.mail, color: Colors.orange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              profileController.updateProfile({
                'companyName': shopNameController.text,
                'fullName': ownerNameController.text,
                'email': emailController.text,
                'phone': phoneController.text,
              });

              if (profile.addresses.isNotEmpty) {
                profileController.updateAddress(
                  profile.addresses.first.addressID,
                  {
                    'addressLine': streetController.text,
                    'city': cityController.text,
                    'postalCode': postalCodeController.text,
                    'isDefault': true,
                  },
                );
              } else {
                profileController.addAddress({
                  'addressLine': streetController.text,
                  'city': cityController.text,
                  'postalCode': postalCodeController.text,
                  'isDefault': true,
                });
              }

              Get.back();
              Get.snackbar(
                'Success',
                'Profile updated successfully',
                backgroundColor: Colors.green[100],
                colorText: Colors.green[800],
              );

              // Reload profile
              _loadProfileData();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Change Password Dialog
  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final showCurrentPassword = false.obs;
    final showNewPassword = false.obs;
    final showConfirmPassword = false.obs;

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.lock, color: Colors.orange),
            SizedBox(width: 12),
            Text('Change Password'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() => TextField(
                controller: currentPasswordController,
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  prefixIcon: Icon(Icons.lock, color: Colors.orange),
                  suffixIcon: IconButton(
                    icon: Icon(
                      showCurrentPassword.value
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () => showCurrentPassword.toggle(),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                obscureText: !showCurrentPassword.value,
              )),
              SizedBox(height: 16),

              Obx(() => TextField(
                controller: newPasswordController,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  prefixIcon: Icon(Icons.lock_outline, color: Colors.orange),
                  suffixIcon: IconButton(
                    icon: Icon(
                      showNewPassword.value
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () => showNewPassword.toggle(),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                  helperText: 'At least 6 characters',
                ),
                obscureText: !showNewPassword.value,
              )),
              SizedBox(height: 16),

              Obx(() => TextField(
                controller: confirmPasswordController,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: Icon(Icons.lock_outline, color: Colors.orange),
                  suffixIcon: IconButton(
                    icon: Icon(
                      showConfirmPassword.value
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () => showConfirmPassword.toggle(),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                obscureText: !showConfirmPassword.value,
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (currentPasswordController.text.isEmpty) {
                Get.snackbar('Error', 'Please enter current password',
                    backgroundColor: Colors.red[100],
                    colorText: Colors.red[800]);
                return;
              }

              if (newPasswordController.text.length < 6) {
                Get.snackbar('Error', 'Password must be at least 6 characters',
                    backgroundColor: Colors.red[100],
                    colorText: Colors.red[800]);
                return;
              }

              if (newPasswordController.text != confirmPasswordController.text) {
                Get.snackbar('Error', 'Passwords do not match',
                    backgroundColor: Colors.red[100],
                    colorText: Colors.red[800]);
                return;
              }

              profileController.changePassword(
                currentPasswordController.text,
                newPasswordController.text,
              );
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Change', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Logout Confirmation Dialog
  void _confirmLogout() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 12),
            Text('Logout'),
          ],
        ),
        content: Text(
          'Are you sure you want to logout from your supplier account?',
          style: TextStyle(color: Colors.grey[700], fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              authController.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }

  /// Format date helper
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}