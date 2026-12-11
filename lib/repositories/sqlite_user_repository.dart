import '../data/app_database.dart';
import '../exceptions/email_already_registered_error.dart';
import '../models/member.dart';
import '../models/stored_credentials.dart';
import 'user_repository.dart';

class SqliteUserRepository implements UserRepository {
  final AppDatabase _db;

  SqliteUserRepository([AppDatabase? db]) : _db = db ?? AppDatabase();

  @override
  Future<Member> create({
    required String name,
    required String email,
    required String passwordHash,
    required String salt,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (await findByEmail(normalizedEmail) != null) {
      throw const EmailAlreadyRegisteredError();
    }
    final id = await _db.insert('users', {
      'name': name,
      'email': normalizedEmail,
      'password_hash': passwordHash,
      'salt': salt,
      'created_at': DateTime.now().toIso8601String(),
    });
    return Member(id: id, name: name, email: normalizedEmail);
  }

  @override
  Future<StoredCredentials?> findByEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final rows = await _db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return StoredCredentials(
      userId: row['id'] as int,
      name: row['name'] as String,
      email: row['email'] as String,
      passwordHash: row['password_hash'] as String,
      salt: row['salt'] as String,
    );
  }
}
