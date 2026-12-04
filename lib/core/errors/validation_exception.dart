import 'app_exception.dart';

class ValidationException extends AppException {
  final String? field;

  const ValidationException(String message, {this.field, String? code})
    : super(message, code: code ?? 'VALIDATION_ERROR');
}
