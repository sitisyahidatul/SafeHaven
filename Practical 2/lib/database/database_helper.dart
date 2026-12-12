import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import '../models/shelter.dart';
import '../services/password_hasher.dart';
import 'seed_data.dart';

/// The database agent. EVERY SQL statement in SafeHaven lives in this file.
/// Screens and services call the methods below and never write SQL.
///
/// All values go in through `?` placeholders (whereArgs / arguments), never by
/// joining strings, so user input can not change the meaning of a query.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'safehaven.db';
  static const int _dbVersion = 1;

  Database? _db;
  Future<Database>? _opening;

  /// Opens the database the first time it is needed, then reuses it.
  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    try {
      _db = await (_opening ??= _open());
      return _db!;
    } catch (_) {
      _opening = null; // allow a retry after a failure
      rethrow;
    }
  }

  Future<Database> _open() async {
    // On the web there is no folder, the name is the key in browser storage.
    final path = kIsWeb ? _dbName : p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  // ---------------------------------------------------------------- schema
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        name          TEXT    NOT NULL,
        email         TEXT    NOT NULL UNIQUE,
        phone         TEXT    NOT NULL DEFAULT '',
        password_hash TEXT    NOT NULL,
        role          TEXT    NOT NULL DEFAULT 'user'
                      CHECK (role IN ('user', 'volunteer'))
      )''');

    await db.execute('''
      CREATE TABLE volunteer_codes (
        code TEXT PRIMARY KEY
      )''');

    await db.execute('''
      CREATE TABLE shelters (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        name        TEXT    NOT NULL,
        address     TEXT    NOT NULL,
        type        TEXT    NOT NULL,
        latitude    REAL    NOT NULL,
        longitude   REAL    NOT NULL,
        capacity    INTEGER NOT NULL CHECK (capacity > 0),
        occupied    INTEGER NOT NULL DEFAULT 0
                    CHECK (occupied >= 0 AND occupied <= capacity),
        phone       TEXT    NOT NULL,
        is_open     INTEGER NOT NULL DEFAULT 1,
        facilities  TEXT    NOT NULL DEFAULT '',
        created_by  INTEGER NOT NULL,
        FOREIGN KEY (created_by) REFERENCES users (id) ON DELETE CASCADE
      )''');

    await db.execute(
        'CREATE INDEX idx_shelters_created_by ON shelters (created_by)');

    await _seed(db);
  }

  /// Runs once, right after the tables are created.
  Future<void> _seed(Database db) async {
    for (final code in kSeedVolunteerCodes) {
      await db.insert('volunteer_codes', {'code': code});
    }

    int? volunteerId;
    for (final u in kSeedUsers) {
      final email = u[1] as String;
      final role = u[3] as UserRole;
      final id = await db.insert('users', {
        'name': u[0],
        'email': email,
        'phone': u[2],
        'role': role.name,
        'password_hash': PasswordHasher.hash(email, u[4] as String),
      });
      if (role == UserRole.volunteer) volunteerId = id;
    }

    for (final row in kSeedShelters) {
      await db.insert('shelters', {...row, 'created_by': volunteerId});
    }
  }

  // ------------------------------------------------------ SHELTERS (CRUD)

  /// CREATE: insert a new shelter and return the new row id.
  Future<int> createShelter(Shelter shelter) async {
    final db = await database;
    final row = shelter.toMap()..remove('id'); // let SQLite assign the id
    return db.insert('shelters', row);
  }

  /// READ: every shelter, A-Z by name (the app sorts by distance afterwards).
  Future<List<Shelter>> readShelters() async {
    final db = await database;
    final rows = await db.query('shelters', orderBy: 'name COLLATE NOCASE');
    return rows.map(Shelter.fromMap).toList();
  }

  /// READ: one shelter by id, or null if it does not exist.
  Future<Shelter?> readShelterById(int id) async {
    final db = await database;
    final rows =
        await db.query('shelters', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : Shelter.fromMap(rows.first);
  }

  /// UPDATE: save the changes of an existing shelter. Returns rows changed.
  /// The owner (`created_by`) is never changed by an edit.
  Future<int> updateShelter(Shelter shelter) async {
    final id = shelter.id;
    if (id == null) {
      throw ArgumentError('Cannot update a shelter that has no id.');
    }
    final db = await database;
    final row = shelter.toMap()
      ..remove('id')
      ..remove('created_by');
    return db.update('shelters', row, where: 'id = ?', whereArgs: [id]);
  }

  /// DELETE: remove a shelter. Returns rows deleted (1 or 0).
  Future<int> deleteShelter(int id) async {
    final db = await database;
    return db.delete('shelters', where: 'id = ?', whereArgs: [id]);
  }

  /// How many shelters a volunteer added (uses the foreign key `created_by`).
  Future<int> countSheltersByUser(int userId) async {
    final db = await database;
    final rows = await db.rawQuery(
        'SELECT COUNT(*) AS total FROM shelters WHERE created_by = ?',
        [userId]);
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // ----------------------------------------------------------------- USERS

  Future<int> createUser(AppUser user, String passwordHash) async {
    final db = await database;
    final row = user.toMap()
      ..remove('id')
      ..['password_hash'] = passwordHash;
    return db.insert('users', row);
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final rows = await db.query('users',
        columns: ['id'],
        where: 'email = ?',
        whereArgs: [email.trim().toLowerCase()],
        limit: 1);
    return rows.isNotEmpty;
  }

  /// Returns the user when the email and password hash match, else null.
  Future<AppUser?> authenticate(String email, String passwordHash) async {
    final db = await database;
    final rows = await db.query('users',
        where: 'email = ? AND password_hash = ?',
        whereArgs: [email.trim().toLowerCase(), passwordHash],
        limit: 1);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  /// Edit profile: only name and phone can change.
  Future<int> updateUserProfile(AppUser user) async {
    final id = user.id;
    if (id == null) throw ArgumentError('Cannot update a user without an id.');
    final db = await database;
    return db.update('users', {'name': user.name, 'phone': user.phone},
        where: 'id = ?', whereArgs: [id]);
  }

  /// Change password: store the new hash for this user.
  Future<int> updatePassword(int userId, String newPasswordHash) async {
    final db = await database;
    return db.update('users', {'password_hash': newPasswordHash},
        where: 'id = ?', whereArgs: [userId]);
  }

  Future<bool> isValidVolunteerCode(String code) async {
    final db = await database;
    final rows = await db.query('volunteer_codes',
        where: 'code = ?',
        whereArgs: [code.trim().toUpperCase()],
        limit: 1);
    return rows.isNotEmpty;
  }
}
