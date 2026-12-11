import '../exceptions/email_already_registered_error.dart';
import '../models/member.dart';
import '../models/stored_credentials.dart';
import 'user_repository.dart';

class InMemoryUserRepository implements UserRepository {
  final Map<String, StoredCredentials> _usersByEmail = {};
  int _nextId = 1;

  @override
  Future<Member> create({
    required String name,
    required String email,
    required String passwordHash,
    required String salt,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_usersByEmail.containsKey(normalizedEmail)) {
      throw const EmailAlreadyRegisteredError();
    }
    final id = _nextId++;
    _usersByEmail[normalizedEmail] = StoredCredentials(
      userId: id,
      name: name,
      email: normalizedEmail,
      passwordHash: passwordHash,
      salt: salt,
    );
    return Member(id: id, name: name, email: normalizedEmail);
  }

  @override
  Future<StoredCredentials?> findByEmail(String email) async =>
      _usersByEmail[email.trim().toLowerCase()];
}
