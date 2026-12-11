import 'error_code.dart';

abstract class AppException implements Exception {
  final ErrorCode code;

  const AppException(this.code);

  @override
  String toString() => '$runtimeType(${code.name})';
}
