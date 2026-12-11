abstract class PasswordHasher {
  String generateSalt();
  String hash(String password, String salt);
}
