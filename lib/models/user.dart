class User {
  final String id;
  final String name;
  final String email;
  final String campusId;
  final String phone;
  final UserType userType;
  final double walletBalance;
  final String? profileImage;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.campusId,
    required this.phone,
    required this.userType,
    this.walletBalance = 0.0,
    this.profileImage,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      campusId: json['campusId'],
      phone: json['phone'],
      userType: UserType.values.firstWhere(
        (e) => e.toString() == 'UserType.${json['userType']}',
      ),
      walletBalance: json['walletBalance']?.toDouble() ?? 0.0,
      profileImage: json['profileImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'campusId': campusId,
      'phone': phone,
      'userType': userType.toString().split('.').last,
      'walletBalance': walletBalance,
      'profileImage': profileImage,
    };
  }
}

enum UserType {
  student,
  staff,
  vendor,
  admin,
}
