class UserEntity {
  final String id, firstName, lastName, email, phone, city, address, avatarUrl;

  const UserEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.address,
    required this.avatarUrl,
  });

  String get fullName => '$firstName $lastName'.trim();

  UserEntity withAddress(String value) => UserEntity(
        id: id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        city: city,
        address: value,
        avatarUrl: avatarUrl,
      );
}
