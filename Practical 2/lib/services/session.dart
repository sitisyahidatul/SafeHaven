import '../database/database_helper.dart';
import '../models/app_user.dart';
import 'password_hasher.dart';

// Screens import UserRole / AppUser through this file.
export '../models/app_user.dart';

/// Who is logged in, and what they may do.
/// Accounts and volunteer codes now live in the database; this class only
/// remembers the current user while the app is open and asks DatabaseHelper
/// to check logins and registrations.
class Session {
  static final DatabaseHelper _db = DatabaseHelper.instance;

  static AppUser? current;

  /// Only volunteers may add or edit shelters.
  static bool get canEdit => current?.role == UserRole.volunteer;

  /// A volunteer may edit only the shelters they added themselves:
  /// compare the shelter's `created_by` column with the logged-in user's id.
  static bool canEditShelter(int createdBy) =>
      canEdit && current?.id == createdBy;

  static Future<bool> isValidVolunteerCode(String code) =>
      _db.isValidVolunteerCode(code);

  static Future<bool> emailExists(String email) => _db.emailExists(email);

  /// Saves a new account. The password is hashed before it is stored.
  static Future<void> register(String name, String email, UserRole role,
      {required String password, String phone = ''}) async {
    final key = email.trim().toLowerCase();
    final user = AppUser(
        name: name.trim(), email: key, role: role, phone: phone.trim());
    await _db.createUser(user, PasswordHasher.hash(key, password));
  }

  /// Returns true and sets [current] when the email and password are correct.
  static Future<bool> login(String email, String password) async {
    final key = email.trim().toLowerCase();
    final user = await _db.authenticate(key, PasswordHasher.hash(key, password));
    current = user;
    return user != null;
  }

  /// Edit profile: saved in the `users` table.
  static Future<void> updateProfile(
      {required String name, required String phone}) async {
    final u = current;
    if (u == null) return;
    final updated = u.copyWith(name: name.trim(), phone: phone.trim());
    await _db.updateUserProfile(updated);
    current = updated;
  }

  /// Change password: checks the current password first, then saves the new
  /// hash in the `users` table. Returns false if the current password is wrong.
  static Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    final u = current;
    final id = u?.id;
    if (u == null || id == null) return false;
    final ok = await _db.authenticate(
        u.email, PasswordHasher.hash(u.email, currentPassword));
    if (ok == null) return false;
    await _db.updatePassword(id, PasswordHasher.hash(u.email, newPassword));
    return true;
  }

  static void logout() => current = null;
}
