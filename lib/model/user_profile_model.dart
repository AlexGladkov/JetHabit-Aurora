// UserProfile — single user record (id always = 1).

class UserProfileModel {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;
  final String? avatarUri;

  const UserProfileModel({
    this.id = 1,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.avatarUri,
  });

  UserProfileModel copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    String? avatarUri,
  }) {
    return UserProfileModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUri: avatarUri ?? this.avatarUri,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'avatarUri': avatarUri,
    };
  }

  factory UserProfileModel.fromMap(Map<String, dynamic> map) {
    return UserProfileModel(
      id: map['id'] as int? ?? 1,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String? ?? '',
      avatarUri: map['avatarUri'] as String?,
    );
  }
}
