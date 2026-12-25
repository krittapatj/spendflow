import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendflow/app/launch_splash.dart';

void main() {
  testWidgets('Cold start does not consume the splash display time', (
    tester,
  ) async {
    final frame = Completer<void>();
    await tester.pumpWidget(
      LaunchSplash(firstFrame: frame.future, child: const SizedBox.expand()),
    );
    final title = find.text('SpendFlow', findRichText: true);
    await tester.pump(const Duration(seconds: 5));
    expect(title, findsOneWidget);
    frame.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));
    expect(title, findsOneWidget);
    await tester.pumpAndSettle();
    expect(title, findsNothing);
  });

  for (final size in const [Size(320, 568), Size(800, 1280), Size(740, 360)]) {
    testWidgets('Launch shows once and releases the dashboard at $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var taps = 0;
      Widget app() => LaunchSplash(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
        ),
      );
      await tester.pumpWidget(app());
      final logo = find.image(
        const AssetImage('assets/icons/morning_river.png'),
      );
      final scene = find.image(
        const AssetImage('assets/images/river_landscape.png'),
      );
      final name = find.text('SpendFlow', findRichText: true);
      expect(logo, findsOneWidget);
      expect(
        tester.getBottomLeft(name).dy,
        lessThan(tester.getTopLeft(scene).dy),
      );
      await tester.tapAt(size.center(Offset.zero));
      expect(taps, 0);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
      expect(logo, findsNothing);
      await tester.tapAt(size.center(Offset.zero));
      expect(taps, 1);
      await tester.pumpWidget(app());
      expect(name, findsNothing);
    });
  }
}
