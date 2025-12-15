import 'package:flutter/material.dart';
import 'package:gass_now_bd_app/controller/profile_controller.dart';
import 'package:gass_now_bd_app/models/user_profile_model.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../controller/auth_controller.dart';

class CustomerProfileScreen extends StatefulWidget {
  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final ProfileController profileController = Get.put(ProfileController());
  final AuthController authController = Get.find<AuthController>();

  late String userName = '';
  late String fullName = '';
  late String userEmail = '';
  late String userPhone = '';
  late String userType = '';
  late DateTime lastLoginTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  // âœ… Load user info from SharedPreferences
  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      userName = prefs.getString('user_name') ?? 'User';
      fullName = prefs.getString('full_name') ?? 'User';
      userEmail = prefs.getString('email') ?? 'Not provided';
      userPhone = prefs.getString('user_phone') ?? 'Not provided';
      userType = prefs.getString('user_type') ?? 'Customer';

      // Get or create login time
      String? savedLoginTime = prefs.getString('last_login_time');
      if (savedLoginTime != null) {
        lastLoginTime = DateTime.parse(savedLoginTime);
      } else {
        lastLoginTime = DateTime.now();
        prefs.setString('last_login_time', lastLoginTime.toIso8601String());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () => _showEditProfileDialog(),
          ),
        ],
      ),
      body: Obx(() {
        if (profileController.isLoading.value &&
            profileController.profile.value == null) {
          return Center(child: CircularProgressIndicator());
        }

        final profile = profileController.profile.value;

        return RefreshIndicator(
          onRefresh: () async {
            await profileController.loadProfile();
            await _loadUserInfo();
          },
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // âœ… Profile Header - Only Full Name
                _buildProfileHeader(),

                SizedBox(height: 16),

                // Login Information Card
                _buildLoginInfoCard(),

                SizedBox(height: 16),

                // Stats Cards
                _buildStatsSection(),

                SizedBox(height: 16),

                // âœ… Personal Information - Updated with Full Name
                _buildPersonalInfo(),

                SizedBox(height: 16),

                // Addresses Section
                _buildAddressesSection(),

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

  // âœ… FIXED: Profile header with only full name
  Widget _buildProfileHeader() {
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
          // Avatar with initials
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
              child: Text(
                fullName.isNotEmpty ? fullName[0].toUpperCase() : 'C',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),
          ),

          SizedBox(height: 16),

          // âœ… FIXED: Display only full name (not username)
          Text(
            fullName.isEmpty ? 'Customer' : fullName,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 12),

          // Loyalty Points Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.stars, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Obx(
                      () => Text(
                    '${profileController.profile.value?.loyaltyPoints ?? 0} Points',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginInfoCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.login, size: 20, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                'Account Information',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.blue.shade900,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Last Login:',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
              Text(
                DateFormat('MMM dd, yyyy - hh:mm a').format(lastLoginTime),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Member Since:',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
              Obx(
                    () => Text(
                  profileController.profile.value?.createdAt != null
                      ? DateFormat('MMM dd, yyyy')
                      .format(profileController.profile.value!.createdAt)
                      : 'Loading...',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Obx(() {
      final stats = profileController.stats;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Orders',
                stats['totalOrders']?.toString() ?? '0',
                Icons.shopping_bag,
                Colors.blue,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Total Spent',
                '\$${stats['totalSpent']?.toStringAsFixed(2) ?? '0.00'}',
                Icons.attach_money,
                Colors.green,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Pending',
                stats['pendingOrders']?.toString() ?? '0',
                Icons.hourglass_empty,
                Colors.orange,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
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
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // âœ… FIXED: Personal Information with Full Name and User Type field added
  Widget _buildPersonalInfo() {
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
              'Personal Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Divider(height: 1),
          // âœ… User Name
          _buildInfoTile(
            Icons.account_circle,
            'User Name',
            userName,
            Colors.purple,
          ),
          Divider(height: 1, indent: 56),
          // âœ… Full Name
          _buildInfoTile(
            Icons.person,
            'Full Name',
            fullName,
            Colors.blue,
          ),
          Divider(height: 1, indent: 56),
          // âœ… Email
          _buildInfoTile(
            Icons.email,
            'Email',
            userEmail,
            Colors.red,
          ),
          Divider(height: 1, indent: 56),
          // âœ… Phone
          _buildInfoTile(
            Icons.phone,
            'Phone Number',
            userPhone,
            Colors.green,
          ),
          Divider(height: 1, indent: 56),
          // âœ… NEW: User Type
          _buildInfoTile(
            Icons.category,
            'Account Type',
            userType,
            Colors.teal,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
      IconData icon, String label, String value, Color color) {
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
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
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

  Widget _buildAddressesSection() {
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Delivery Addresses',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showAddAddressDialog(),
                  icon: Icon(Icons.add, size: 18),
                  label: Text('Add'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1),
          Obx(() {
            if (profileController.addresses.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.location_off, size: 48, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No addresses added yet',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: profileController.addresses.length,
              separatorBuilder: (context, index) => Divider(height: 1),
              itemBuilder: (context, index) {
                final address = profileController.addresses[index];
                return _buildAddressItem(address);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAddressItem(AddressModel address) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: address.isDefault
              ? Colors.orange.withOpacity(0.1)
              : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          address.isDefault ? Icons.home : Icons.location_on,
          color: address.isDefault ? Colors.orange : Colors.grey.shade600,
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              address.addressLine,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          if (address.isDefault)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Default',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      subtitle: address.city != null
          ? Text(
          '${address.city}${address.postalCode != null ? ' - ${address.postalCode}' : ''}')
          : null,
      trailing: PopupMenuButton(
        icon: Icon(Icons.more_vert),
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit, size: 18, color: Colors.grey.shade700),
                SizedBox(width: 12),
                Text('Edit'),
              ],
            ),
          ),
          if (!address.isDefault)
            PopupMenuItem(
              value: 'default',
              child: Row(
                children: [
                  Icon(Icons.check_circle, size: 18, color: Colors.grey.shade700),
                  SizedBox(width: 12),
                  Text('Set as Default'),
                ],
              ),
            ),
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, size: 18, color: Colors.red),
                SizedBox(width: 12),
                Text('Delete', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
        onSelected: (value) {
          if (value == 'edit') {
            _showEditAddressDialog(address);
          } else if (value == 'default') {
            _setDefaultAddress(address);
          } else if (value == 'delete') {
            _confirmDeleteAddress(address);
          }
        },
      ),
    );
  }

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
              ),
            ),
          ),
          Divider(height: 1),
          ListTile(
            leading: Icon(Icons.lock, color: Colors.orange),
            title: Text('Change Password'),
            trailing: Icon(Icons.chevron_right),
            onTap: () => _showChangePasswordDialog(),
          ),
          Divider(height: 1),
          ListTile(
            leading: Icon(Icons.history, color: Colors.blue),
            title: Text('Order History'),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Get.toNamed('/order-history'),
          ),
          Divider(height: 1),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () => _confirmLogout(),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: fullName);
    final userNameController = TextEditingController(text: userName);

    Get.dialog(
      AlertDialog(
        title: Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: userNameController,
                enabled: false,
                decoration: InputDecoration(
                  labelText: 'User Name',
                  prefixIcon: Icon(Icons.account_circle),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.grey[50],
                  helperText: 'Username cannot be changed',
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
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
                'fullName': nameController.text,
              });
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddAddressDialog() {
    final addressController = TextEditingController();
    final cityController = TextEditingController();
    final postalController = TextEditingController();
    final isDefault = false.obs;

    Get.dialog(
      AlertDialog(
        title: Text('Add New Address'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: 'Address Line',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              SizedBox(height: 16),
              TextField(
                controller: cityController,
                decoration: InputDecoration(
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_city),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: postalController,
                decoration: InputDecoration(
                  labelText: 'Postal Code',
                  prefixIcon: Icon(Icons.mail),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              Obx(() => CheckboxListTile(
                title: Text('Set as default address'),
                value: isDefault.value,
                onChanged: (value) => isDefault.value = value ?? false,
                controlAffinity: ListTileControlAffinity.leading,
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
              if (addressController.text.isEmpty) {
                Get.snackbar('Error', 'Please enter address');
                return;
              }
              profileController.addAddress({
                'addressLine': addressController.text,
                'city': cityController.text,
                'postalCode': postalController.text,
                'isDefault': isDefault.value,
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditAddressDialog(AddressModel address) {
    final addressController = TextEditingController(text: address.addressLine);
    final cityController = TextEditingController(text: address.city);
    final postalController = TextEditingController(text: address.postalCode);
    final isDefault = address.isDefault.obs;

    Get.dialog(
      AlertDialog(
        title: Text('Edit Address'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: 'Address Line',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              SizedBox(height: 16),
              TextField(
                controller: cityController,
                decoration: InputDecoration(
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_city),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: postalController,
                decoration: InputDecoration(
                  labelText: 'Postal Code',
                  prefixIcon: Icon(Icons.mail),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              Obx(() => CheckboxListTile(
                title: Text('Set as default address'),
                value: isDefault.value,
                onChanged: (value) => isDefault.value = value ?? false,
                controlAffinity: ListTileControlAffinity.leading,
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
              profileController.updateAddress(address.addressID, {
                'addressLine': addressController.text,
                'city': cityController.text,
                'postalCode': postalController.text,
                'isDefault': isDefault.value,
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _setDefaultAddress(AddressModel address) {
    profileController.updateAddress(address.addressID, {
      'addressLine': address.addressLine,
      'city': address.city,
      'postalCode': address.postalCode,
      'isDefault': true,
    });
  }

  void _confirmDeleteAddress(AddressModel address) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Address'),
        content: Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              profileController.deleteAddress(address.addressID);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text('Change Password'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPasswordController,
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              SizedBox(height: 16),
              TextField(
                controller: newPasswordController,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              SizedBox(height: 16),
              TextField(
                controller: confirmPasswordController,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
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
              if (newPasswordController.text !=
                  confirmPasswordController.text) {
                Get.snackbar('Error', 'Passwords do not match');
                return;
              }
              profileController.changePassword(
                currentPasswordController.text,
                newPasswordController.text,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Change', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout() {
    Get.dialog(
      AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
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
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}