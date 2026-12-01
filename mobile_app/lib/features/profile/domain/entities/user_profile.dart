import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phone,
    this.image,
  });

  final String id;
  final String firstName;
  final String lastName;

  /// Email and phone are only present on the user's OWN profile; the public
  /// profile (used by the send page) does not expose them.
  final String? email;
  final String? phone;

  /// Relative path on the server, e.g. /uploads/users/abc.jpg
  final String? image;

  String get fullName => '$firstName $lastName'.trim();

  @override
  List<Object?> get props => [id, firstName, lastName, email, phone, image];
}
