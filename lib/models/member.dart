import 'user.dart';

class Member extends User {
  final int id;
  final String name;
  final String email;

  const Member({
    required this.id,
    required this.name,
    required this.email,
  });

  @override
  String get displayName => name;

  @override
  bool get persistsData => true;
}
