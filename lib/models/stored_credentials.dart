class StoredCredentials {
  final int userId;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;

  const StoredCredentials({
    required this.userId,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
  });
}
