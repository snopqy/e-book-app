class Member {
  final int? id;
  final String username;
  final String password;
  final String fullname;
  final String email;
  final String phone;
  final String role; // 'user' or 'admin'
  final String createdAt;

  Member({
    this.id,
    required this.username,
    required this.password,
    required this.fullname,
    required this.email,
    required this.phone,
    this.role = 'user',
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'fullname': fullname,
      'email': email,
      'phone': phone,
      'role': role,
      'created_at': createdAt,
    };
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] as int?,
      username: map['username'] as String,
      password: map['password'] as String,
      fullname: map['fullname'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      role: map['role'] as String? ?? 'user',
      createdAt: map['created_at'] as String?,
    );
  }
}
