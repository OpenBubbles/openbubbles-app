import 'package:bluebubbles/app/animations/echo_effect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [320.0, 720.0]) {
    testWidgets('Echo can replay without blocking taps at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      int taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (c) => TextButton(
                onPressed: () {
                  playEchoEffect(c, 'Hello 👋', taps++ > 0);
                },
                child: const Text('Play'),
              ),
            ),
          ),
        ),
      );
      final before = find.byType(CustomPaint).evaluate().length;
      await tester.tap(find.text('Play'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CustomPaint), findsNWidgets(before + 1));
      await tester.tap(find.text('Play'));
      await tester.pump();
      expect(taps, 2);
      expect(find.byType(CustomPaint), findsNWidgets(before + 1));
      await tester.pumpAndSettle();
      expect(find.byType(CustomPaint), findsNWidgets(before));
    });
  }
  testWidgets('Blank messages and disabled animations do not create overlays', (tester) async {
    late BuildContext target;
    for (final disabled in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: disabled),
            child: Builder(
              builder: (c) {
                target = c;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      final before = find.byType(CustomPaint).evaluate().length;
      playEchoEffect(target, disabled ? 'Some text' : '   ', false);
      await tester.pump();
      expect(find.byType(CustomPaint), findsNWidgets(before));
    }
  });
}
