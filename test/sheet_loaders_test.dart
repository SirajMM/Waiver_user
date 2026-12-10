import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/parser/home/home_parser.dart';
import 'package:waiver_user/backend/parser/ride_option/ride_options_parser.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/ride_option/ride_options_controller.dart';
import 'package:waiver_user/core/widgets/loading_animation.dart';
import 'package:waiver_user/core/widgets/route_trace_loader.dart';
import 'package:waiver_user/view/home/widgets/initial_loading_bottomsheet.dart';
import 'package:waiver_user/view/home/widgets/payment_method_bottom_sheet.dart' as home_sheet;
import 'package:waiver_user/view/home/widgets/trip_type_bottom_sheet.dart';
import 'package:waiver_user/view/ride_options/ride_options_view.dart';

final _api = ApiServices(appBaseUrl: 'https://example.invalid');

/// Home controller with no map, socket, payment or location start-up work.
class _FakeHomeController extends HomeController {
  _FakeHomeController() : super(parser: HomeParser(apiService: _api));

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  // ignore: must_call_super
  void onReady() {}

  @override
  // ignore: must_call_super
  void onClose() {}
}

/// Ride options controller without its start-up API calls.
class _FakeRideOptionsController extends RideOptionsController {
  _FakeRideOptionsController() : super(parser: RideOptionsParser(apiService: _api));

  @override
  // ignore: must_call_super
  void onInit() {}
}

Future<void> _pump(WidgetTester tester, Widget sheet) async {
  // A phone-sized screen (375x812 dp), matching the ScreenUtil design size.
  tester.view.physicalSize = const Size(1125, 2436);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        home: Scaffold(body: Align(alignment: Alignment.bottomCenter, child: sheet)),
      ),
    ),
  );
  await tester.pump();
}

void _expectNewLoader(String message) {
  expect(find.byType(LoadingBottomSheet), findsOneWidget);
  expect(find.byType(RouteTraceLoader), findsOneWidget);
  expect(find.text(message), findsOneWidget);
  expect(find.byType(LoadingBarsAnimation), findsNothing);
}

void main() {
  late _FakeHomeController home;
  late _FakeRideOptionsController rideOptions;

  setUp(() {
    home = Get.put<HomeController>(_FakeHomeController()) as _FakeHomeController;
    rideOptions =
        Get.put<RideOptionsController>(_FakeRideOptionsController()) as _FakeRideOptionsController;
  });
  tearDown(Get.reset);

  group('SHEET-LOADER bottom sheets use the route-trace loader', () {
    testWidgets('SHEET-LOADER-001 Estimated pricing sheet', (tester) async {
      home.isRideOptionsLoading.value = true;
      await _pump(tester, const ConfirmBookingBottomSheet());
      _expectNewLoader('Finding the best fares');
    });

    testWidgets('SHEET-LOADER-002 Payment methods sheet (ride options)', (tester) async {
      rideOptions.isRideOptionsLoading.value = true;
      await _pump(tester, const PaymentMethodBottomSheet());
      _expectNewLoader('Loading payment methods');
    });

    testWidgets('SHEET-LOADER-003 Payment methods sheet (end of ride)', (tester) async {
      home.isRideOptionsLoading.value = true;
      await _pump(tester, const home_sheet.PaymentMethodBottomSheet());
      _expectNewLoader('Loading payment methods');
    });

    testWidgets('SHEET-LOADER-004 Trip modes sheet', (tester) async {
      rideOptions.isRideOptionsLoading.value = true;
      await _pump(tester, const TripTypeBottomSheet());
      _expectNewLoader('Loading trip modes');
    });

    testWidgets('SHEET-LOADER-005 Select vehicle sheet', (tester) async {
      rideOptions.isVehicleLoading.value = true;
      await _pump(tester, const SelectVehicleBottomSheett());
      _expectNewLoader('Loading your vehicles');
    });

    // Guards a real regression: the inner GetX lost its only observable and
    // threw "improper use of a GetX" once loading ended.
    testWidgets('SHEET-LOADER-006 loader switches to content when loading ends', (tester) async {
      // The test font draws text far wider than real fonts, so the existing
      // trip-mode cards overflow here. Ignore overflow only; anything else fails.
      final original = FlutterError.onError;
      final otherErrors = <FlutterErrorDetails>[];
      FlutterError.onError = (details) {
        if (!details.exceptionAsString().contains('RenderFlex overflowed')) {
          otherErrors.add(details);
        }
      };
      addTearDown(() => FlutterError.onError = original);

      rideOptions.isRideOptionsLoading.value = true;
      await _pump(tester, const TripTypeBottomSheet());
      rideOptions.isRideOptionsLoading.value = false;
      await tester.pump();

      FlutterError.onError = original;
      expect(otherErrors, isEmpty, reason: otherErrors.map((e) => e.exceptionAsString()).join('\n'));
      expect(find.byType(LoadingBottomSheet), findsNothing);
      expect(find.text('Trip Modes'), findsOneWidget);
    });
  });
}
