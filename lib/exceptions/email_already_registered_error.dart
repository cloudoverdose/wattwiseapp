import 'app_exception.dart';
import 'error_code.dart';

class EmailAlreadyRegisteredError extends AppException {
  const EmailAlreadyRegisteredError()
      : super(ErrorCode.emailAlreadyRegistered);
}
