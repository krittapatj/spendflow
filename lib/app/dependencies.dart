import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spendflow/core/clock/app_clock.dart';
import 'package:spendflow/core/clock/clock_provider.dart';

abstract final class AppDependencies {
  static ProviderScope createScope({required Widget child, AppClock? clock}) {
    return ProviderScope(
      overrides: [if (clock != null) appClockProvider.overrideWithValue(clock)],
      child: child,
    );
  }
}
