import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiver_user/core/widgets/route_trace_loader.dart';

Widget _host({bool reduceMotion = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: const Scaffold(
          backgroundColor: Colors.white,
          body: Center(child: RouteTraceLoader()),
        ),
      ),
    );

void main() {
  testWidgets('loops through a full cycle without errors', (tester) async {
    await tester.pumpWidget(_host());
    // Two full loops in small steps covers every phase, including the wrap-around.
    for (var ms = 0; ms <= 5600; ms += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduce motion shows a static frame (no endless animation)',
      (tester) async {
    await tester.pumpWidget(_host(reduceMotion: true));
    // Would time out if the animation kept repeating.
    await tester.pumpAndSettle();
    expect(find.byType(RouteTraceLoader), findsOneWidget);
  });

  testWidgets('stops ticking when removed (controller disposed)',
      (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
