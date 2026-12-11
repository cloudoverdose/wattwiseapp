import '../core/defaults.dart';
import '../exceptions/email_already_registered_error.dart';
import '../exceptions/error_code.dart';
import '../exceptions/invalid_data_error.dart';
import '../exceptions/login_failed_error.dart';
import '../models/guest.dart';
import '../models/member.dart';
import '../repositories/user_repository.dart';
import 'password_hasher.dart';

class AuthService {
  final UserRepository _users;
  final PasswordHasher _hasher;

  const AuthService(this._users, this._hasher);

  Future<Member> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (password.length < minPasswordLength) {
      throw const InvalidDataError(ErrorCode.invalidPassword);
    }
    final normalizedEmail = email.trim().toLowerCase();
    if (await _users.findByEmail(normalizedEmail) != null) {
      throw const EmailAlreadyRegisteredError();
    }
    final salt = _hasher.generateSalt();
    final passwordHash = _hasher.hash(password, salt);
    return _users.create(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: passwordHash,
      salt: salt,
    );
  }

  Future<Member> login({
    required String email,
    required String password,
  }) async {
    final credentials = await _users.findByEmail(email.trim().toLowerCase());
    if (credentials == null) {
      throw const LoginFailedError();
    }
    final candidateHash = _hasher.hash(password, credentials.salt);
    if (candidateHash != credentials.passwordHash) {
      throw const LoginFailedError();
    }
    return Member(
      id: credentials.userId,
      name: credentials.name,
      email: credentials.email,
    );
  }

  Guest continueAsGuest() => const Guest();
}
