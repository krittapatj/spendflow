import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/foundation_test_app.dart';

void main() {
  const screenSizes = <String, Size>{
    'Small Android': Size(320, 640),
    'Standard Android': Size(360, 800),
    'Large Android': Size(412, 915),
  };

  group('Responsive Layout', () {
    for (final entry in screenSizes.entries) {
      testWidgets('${entry.key} displays all main screens '
          'without layout errors', (tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = entry.value;

        addTearDown(tester.view.resetPhysicalSize);

        addTearDown(tester.view.resetDevicePixelRatio);

        final app = FoundationTestApp();

        try {
          await app.pump(tester);

          expect(tester.takeException(), isNull);

          const destinations = [
            'nav_dashboard',
            'nav_calendar',
            'nav_expenses',
            'nav_reports',
            'nav_settings',
          ];

          for (final key in destinations) {
            await app.tapDestination(tester, key);

            expect(
              find.byKey(const Key('app_bottom_navigation')),
              findsOneWidget,
            );

            expect(
              tester.takeException(),
              isNull,
              reason: '${entry.key} failed on $key',
            );
          }
        } finally {
          await app.dispose(tester);
        }
      });
    }
  });
}
