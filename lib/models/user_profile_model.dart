class UserProfile {
  final String userID;
  final String fullName;
  final String email;
  final String phone;
  final String userType;
  final DateTime createdAt;

  // Supplier fields
  final String? companyName;
  final String? licenseNumber;
  final double? totalEarnings;

  // Customer fields
  final int? loyaltyPoints;

  // Addresses
  final List<AddressModel> addresses;

  UserProfile({
    required this.userID,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.userType,
    required this.createdAt,
    this.companyName,
    this.licenseNumber,
    this.totalEarnings,
    this.loyaltyPoints,
    this.addresses = const [],
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userID: json['userID'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      userType: json['userType'] ?? 'Customer',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      companyName: json['companyName'],
      licenseNumber: json['licenseNumber'],
      totalEarnings: json['totalEarnings']?.toDouble(),
      loyaltyPoints: json['loyaltyPoints'],
      addresses: json['addresses'] != null
          ? (json['addresses'] as List)
          .map((addr) => AddressModel.fromJson(addr))
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userID': userID,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'userType': userType,
      'createdAt': createdAt.toIso8601String(),
      'companyName': companyName,
      'licenseNumber': licenseNumber,
      'totalEarnings': totalEarnings,
      'loyaltyPoints': loyaltyPoints,
      'addresses': addresses.map((addr) => addr.toJson()).toList(),
    };
  }
}

class AddressModel {
  final String addressID;
  final String addressLine;
  final String? city;
  final String? postalCode;
  final bool isDefault;

  AddressModel({
    required this.addressID,
    required this.addressLine,
    this.city,
    this.postalCode,
    this.isDefault = false,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      addressID: json['addressID'] ?? '',
      addressLine: json['addressLine'] ?? '',
      city: json['city'],
      postalCode: json['postalCode'],
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addressID': addressID,
      'addressLine': addressLine,
      'city': city,
      'postalCode': postalCode,
      'isDefault': isDefault,
    };
  }
}