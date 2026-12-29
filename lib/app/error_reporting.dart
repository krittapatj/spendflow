import 'package:flutter/foundation.dart';

/// Unhandled exceptions and diagnostic context can contain SQL parameters,
/// file paths or user input. Only fixed messages reach the production console.
void installPrivateErrorHandlers() {
  FlutterError.onError = (details) {
    if (details.silent) return;
    FlutterError.presentError(
      const FlutterErrorDetails(
        exception: 'SpendFlow framework error.',
        stack: StackTrace.empty,
      ),
    );
  };
  PlatformDispatcher.instance.onError = (_, _) {
    FlutterError.presentError(
      const FlutterErrorDetails(
        exception: 'SpendFlow asynchronous error.',
        stack: StackTrace.empty,
      ),
    );
    return true;
  };
}
