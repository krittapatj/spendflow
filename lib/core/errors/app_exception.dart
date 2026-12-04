class AppException implements Exception {
  final String message;
  final String? code;
  final Object? cause;

  const AppException(this.message, {this.code, this.cause});

  @override
  String toString() {
    if (code == null) {
      return 'AppException: $message';
    }

    return 'AppException [$code]: $message';
  }
}
