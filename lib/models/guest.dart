import 'user.dart';

class Guest extends User {
  const Guest();

  @override
  String get displayName => 'Guest';

  @override
  bool get persistsData => false;
}
