import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/exceptions/email_already_registered_error.dart';
import 'package:wattwise/exceptions/error_code.dart';
import 'package:wattwise/exceptions/invalid_data_error.dart';
import 'package:wattwise/exceptions/login_failed_error.dart';
import 'package:wattwise/models/guest.dart';
import 'package:wattwise/repositories/in_memory_user_repository.dart';
import 'package:wattwise/services/auth_service.dart';
import 'package:wattwise/services/sha256_password_hasher.dart';

void main() {
  group('AuthService', () {
    test('registers member, hashes password with salt, and enforces unique email',
        () async {
      final users = InMemoryUserRepository();
      final hasher = Sha256PasswordHasher();
      final auth = AuthService(users, hasher);

      final member = await auth.register(
        name: 'Nina',
        email: 'Nina@Example.com',
        password: 'password', // 8 chars
      );
      expect(member.persistsData, isTrue);
      expect(member.email, 'nina@example.com');

      final stored = await users.findByEmail('nina@example.com');
      expect(stored, isNotNull);
      expect(stored!.passwordHash, isNot('password'));
      expect(stored.salt, isNotEmpty);
      expect(hasher.hash('password', 'other_salt'), isNot(stored.passwordHash));

      expect(
        () => auth.register(
          name: 'Other',
          email: 'nina@example.com',
          password: 'password123',
        ),
        throwsA(isA<EmailAlreadyRegisteredError>()),
      );
    });

    test('rejects password shorter than 8 characters on register (B9)',
        () async {
      final users = InMemoryUserRepository();
      final auth = AuthService(users, Sha256PasswordHasher());

      expect(
        () => auth.register(
          name: 'Nina',
          email: 'nina@example.com',
          password: '1234567',
        ),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidPassword),
        ),
      );
      expect(await users.findByEmail('nina@example.com'), isNull);
    });

    test('login verifies credentials and does not check password length',
        () async {
      final users = InMemoryUserRepository();
      final hasher = Sha256PasswordHasher();
      final auth = AuthService(users, hasher);

      await auth.register(
        name: 'Nina',
        email: 'nina@example.com',
        password: 'password',
      );

      final loggedIn = await auth.login(
        email: 'NINA@example.com',
        password: 'password',
      );
      expect(loggedIn.name, 'Nina');

      expect(
        () => auth.login(email: 'nina@example.com', password: 'wrong'),
        throwsA(isA<LoginFailedError>()),
      );
      expect(
        () => auth.login(email: 'unknown@example.com', password: 'abc'),
        throwsA(isA<LoginFailedError>()),
      );

      // Existing account with short legacy password can still log in.
      final salt = hasher.generateSalt();
      await users.create(
        name: 'Legacy',
        email: 'legacy@example.com',
        passwordHash: hasher.hash('1234', salt),
        salt: salt,
      );
      final legacy = await auth.login(
        email: 'legacy@example.com',
        password: '1234',
      );
      expect(legacy.name, 'Legacy');
    });

    test('continueAsGuest returns non-persisting Guest', () {
      final auth = AuthService(
        InMemoryUserRepository(),
        Sha256PasswordHasher(),
      );
      final user = auth.continueAsGuest();
      expect(user, isA<Guest>());
      expect(user.persistsData, isFalse);
    });
  });
}
