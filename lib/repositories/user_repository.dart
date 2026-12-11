import '../models/member.dart';
import '../models/stored_credentials.dart';

abstract class UserRepository {
  Future<Member> create({
    required String name,
    required String email,
    required String passwordHash,
    required String salt,
  });

  Future<StoredCredentials?> findByEmail(String email);
}
