enum UserRole { user, volunteer }

/// User model. Maps to one row of the `users` table.
/// The password hash is NOT part of this object; it only exists in the
/// database and is compared inside DatabaseHelper.authenticate().
class AppUser {
  final int? id;
  final String name;
  final String email;
  final UserRole role;
  final String phone;
  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
  });

  String get roleLabel => role == UserRole.volunteer ? 'Volunteer' : 'User';

  AppUser copyWith({String? name, String? phone}) => AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      role: role,
      phone: phone ?? this.phone);

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name, // 'user' or 'volunteer'
      };

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        id: map['id'] as int?,
        name: map['name'] as String,
        email: map['email'] as String,
        phone: (map['phone'] as String?) ?? '',
        role: UserRole.values.byName(map['role'] as String),
      );
}
