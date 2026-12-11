import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:waiver_user/view/home/widgets/price_breakdown_widget.dart';

/// Synthetic fare values; no real ride data.
Widget _host({required bool collapsible}) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => GetMaterialApp(
        home: Scaffold(
          body: PriceBreakdownWidget(
            amount: '250',
            discount: '25',
            totalPayable: '225',
            collapsible: collapsible,
          ),
        ),
      ),
    );

void main() {
  testWidgets('RIDE-008: collapsible fare shows only "To pay" until tapped, then the breakdown',
      (tester) async {
    await tester.pumpWidget(_host(collapsible: true));
    await tester.pumpAndSettle();

    expect(find.text('To pay'), findsOneWidget);
    expect(find.text('₹ 225'), findsOneWidget);
    expect(find.text('Amount'), findsNothing);
    expect(find.text('Discount'), findsNothing);
    expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);

    await tester.tap(find.text('To pay'));
    await tester.pumpAndSettle();

    expect(find.text('Amount'), findsOneWidget);
    expect(find.text('₹ 250'), findsOneWidget);
    expect(find.text('Discount'), findsOneWidget);
    expect(find.text('-₹ 25'), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_up), findsOneWidget);

    await tester.tap(find.text('To pay'));
    await tester.pumpAndSettle();

    expect(find.text('Amount'), findsNothing);
  });

  testWidgets('RIDE-009: default (trip start screen) keeps the full breakdown, no toggle',
      (tester) async {
    await tester.pumpWidget(_host(collapsible: false));
    await tester.pumpAndSettle();

    expect(find.text('Amount'), findsOneWidget);
    expect(find.text('Discount'), findsOneWidget);
    expect(find.text('To pay'), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_down), findsNothing);

    await tester.tap(find.text('To pay'));
    await tester.pumpAndSettle();
    expect(find.text('Amount'), findsOneWidget);
  });
}
