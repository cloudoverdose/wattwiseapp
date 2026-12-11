import 'app_exception.dart';
import 'error_code.dart';

class DatabaseError extends AppException {
  const DatabaseError() : super(ErrorCode.databaseFailed);
}
