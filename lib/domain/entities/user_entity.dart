class UserEntity {
  final String id, firstName, lastName, email, phone, city, address, avatarUrl;
  final String role;

  const UserEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.address,
    required this.avatarUrl,
    this.role = '',
  });

  String get fullName => '$firstName $lastName'.trim();

  /// Admin হলে Profile এ "Admin Panel" দেখায়
  bool get isAdmin => role.toLowerCase() == 'admin';
}
