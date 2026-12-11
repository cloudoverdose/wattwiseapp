import 'app_exception.dart';
import 'error_code.dart';

class LoginFailedError extends AppException {
  const LoginFailedError() : super(ErrorCode.loginFailed);
}
