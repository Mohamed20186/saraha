import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    super.email,
    super.phone,
    super.image,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      UserProfileModel(
        // Mongoose sends both `id` (virtual) and `_id`.
        id: (json['id'] ?? json['_id']) as String,
        firstName: (json['firstName'] ?? '') as String,
        lastName: (json['lastName'] ?? '') as String,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        image: json['image'] as String?,
      );
}
