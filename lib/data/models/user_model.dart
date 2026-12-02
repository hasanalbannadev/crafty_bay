import '../../core/utils/json_utils.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.phone,
    required super.city,
    required super.address,
    required super.avatarUrl,
    required super.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // কিছু API user কে {user: {...}} এর ভিতরে পাঠায়
    final j = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : json;
    final isAdminFlag = j['is_admin'] == true || j['isAdmin'] == true;
    return UserModel(
      id: idOf(j) ?? '',
      firstName: str(j['first_name']),
      lastName: str(j['last_name']),
      email: str(j['email']),
      phone: str(j['phone']),
      city: str(j['city']),
      address: str(j['address']),
      avatarUrl: str(j['avatar_url']),
      role: str(j['role'] ?? j['user_type'] ?? (isAdminFlag ? 'admin' : '')),
    );
  }
}
