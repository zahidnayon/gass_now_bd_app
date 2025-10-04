class User {
  final String userID;
  final String fullName;
  final String email;
  final String phone;
  final String userType;
  final DateTime createdAt;

  User({
    required this.userID,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.userType,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userID: json['userID'],
      fullName: json['fullName'],
      email: json['email'],
      phone: json['phone'],
      userType: json['userType'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
