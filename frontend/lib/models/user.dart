class User {
  final int userId;
  final String fullName;
  final String email;
  final double totalDonated;
  final DateTime createdAt;
  final List<String> interests;
  final String role;  // 👈 new field

  User({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.totalDonated,
    required this.createdAt,
    this.interests = const [],
    this.role = 'user',  // default to 'user'
  });

  factory User.fromJson(Map<String, dynamic> json) {
    double _toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return User(
      userId: json['user_id'] as int,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      totalDonated: _toDouble(json['total_donated']),
      createdAt: DateTime.parse(json['created_at']),
      interests: json['interests'] != null ? List<String>.from(json['interests']) : [],
      role: json['role'] as String? ?? 'user',  // 👈 parse role, fallback to 'user'
    );
  }

  // Helper to check if user is admin
  bool get isAdmin => role == 'admin';
}
