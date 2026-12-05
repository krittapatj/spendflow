import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_clock.dart';

final appClockProvider = Provider<AppClock>((ref) {
  return const SystemAppClock();
});
