import 'app_exception.dart';

class ValidationException extends AppException {
  final String? field;

  const ValidationException(super.message, {this.field, String? code})
    : super(code: code ?? 'VALIDATION_ERROR');
}
