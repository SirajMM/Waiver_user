import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:waiver_user/backend/api/api_services/api_services.dart';
import 'package:waiver_user/backend/model/app_banner/app_banner_model.dart';
import 'package:waiver_user/backend/parser/home/home_parser.dart';
import 'package:waiver_user/controller/home/home_controller.dart';
import 'package:waiver_user/controller/home/home_offers_controller.dart';
import 'package:waiver_user/core/constrains/get_storage_constants.dart';
import 'package:waiver_user/core/theme/app_theme.dart';
import 'package:waiver_user/view/home/widgets/ride_bottom_sheet.dart';

/// Offers controller with no start-up network calls. Section B requests are
/// answered from [sectionB] or held open with a [Completer] so tests control
/// when they finish. Every query sent is recorded in [queries].
class _FakeOffersController extends HomeOffersController {
  final List<AppBannerSection> fetchedSections = [];
  final List<Map<String, String>> queries = [];
  final List<Completer<AppBannersResponseModel>> pending = [];
  List<AppBanner> sectionB = [];
  bool holdResponses = false;

  /// The user's current position (synthetic), used when a ride has no drop.
  LocationData? fix;

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  LocationData? currentLocation() => fix;

  @override
  Future<AppBannersResponseModel> fetchBanners(AppBannerSection section, Map<String, String> query) {
    fetchedSections.add(section);
    queries.add(query);
    if (holdResponses) {
      final completer = Completer<AppBannersResponseModel>();
      pending.add(completer);
      return completer.future;
    }
    return Future.value(_response(sectionB));
  }
}

/// Home controller with no map, socket, payment or location start-up work.
class _FakeHomeController extends HomeController {
  _FakeHomeController()
    : super(
        parser: HomeParser(apiService: ApiServices(appBaseUrl: 'https://example.invalid')),
      );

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

AppBannersResponseModel _response(List<AppBanner> sectionB) => AppBannersResponseModel(
  status: 200,
  message: 'ok',
  data: AppBannersData(sectionA: const [], sectionB: sectionB),
);

// Synthetic banners; empty image URLs keep the tests off the network.
AppBanner _banner(int slot) => AppBanner(
  id: 'r$slot',
  section: AppBannerSection.b,
  slot: slot,
  locationId: 1,
  locationName: 'testcity',
  image: '',
  imageUrl: '',
  redirectUrl: '',
);

// Synthetic coordinates: a drop point and a different current position.
const _dropLat = 11.25;
const _dropLong = 75.75;
const _dropQuery = {'lat': '11.250000', 'long': '75.750000'};
final _currentFix = LocationData.fromMap({'latitude': 10.5, 'longitude': 76.25});
const _currentQuery = {'lat': '10.500000', 'long': '76.250000'};

Future<(_FakeHomeController, _FakeOffersController)> _pumpSheet(
  WidgetTester tester, {
  required PassengerState state,
  List<AppBanner> banners = const [],
  bool minimised = false,
  bool detailsLoaded = true,
}) async {
  final home = Get.put<HomeController>(_FakeHomeController()) as _FakeHomeController;
  final offers = Get.put<HomeOffersController>(_FakeOffersController()) as _FakeOffersController;
  offers
    ..sectionB = banners
    ..fix = _currentFix;
  home
    ..rideID.value = 'ride-1'
    ..passengerState.value = state
    ..isRideSheetMinimized.value = minimised;
  if (detailsLoaded) {
    home.rideDrop.value = (rideId: 'ride-1', lat: _dropLat, long: _dropLong);
  }
  // A wide, tall window: the sheet takes Get.width (the window), and the
  // test font's square glyphs make the existing price rows wider than real
  // text would.
  tester.view
    ..physicalSize = const Size(900, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      // GetMaterialApp: the sheet sizes itself with Get.width.
      builder: (_, __) => GetMaterialApp(
        theme: AppTheme.lightTheme, // the sheet reads app-specific theme colours
        home: const Scaffold(
          body: Align(alignment: Alignment.bottomCenter, child: RideBottomSheet()),
        ),
      ),
    ),
  );
  await tester.pump(); // banner fetch completes
  await tester.pump(const Duration(milliseconds: 400)); // sheet animations
  return (home, offers);
}

void main() {
  tearDown(Get.reset);

  group('RIDE-001 banners in the expanded sheet', () {
    // The status line each state shows at the top of the sheet.
    const headers = {
      PassengerState.waitingForDriver: 'will be arriving soon',
      PassengerState.driverArrived: 'Your ride OTP is',
      PassengerState.goingToDestination: 'is taking you to your destination',
    };
    for (final MapEntry(key: state, value: header) in headers.entries) {
      testWidgets('shown at the top of the sheet in ${state.name}', (tester) async {
        final (_, offers) = await _pumpSheet(tester, state: state, banners: [_banner(1), _banner(2)]);

        expect(offers.fetchedSections, [AppBannerSection.b]);
        expect(find.text('Explore'), findsOneWidget);
        expect(find.bySemanticsLabel('Offer 1'), findsWidgets);
        final exploreTop = tester.getTopLeft(find.text('Explore')).dy;
        // Above the ride status line, the first thing under the drag handle.
        final status = find.textContaining(header);
        expect(status, findsOneWidget);
        expect(exploreTop, lessThan(tester.getTopLeft(status).dy));
        // Price and Help are still there, below the banners.
        final help = find.text('Help');
        expect(help, findsOneWidget);
        expect(exploreTop, lessThan(tester.getTopLeft(help).dy));
      });
    }
  });

  group('RIDE-002 banners hidden', () {
    testWidgets('in the minimised pill (but still fetched)', (tester) async {
      final (_, offers) = await _pumpSheet(
        tester,
        state: PassengerState.goingToDestination,
        banners: [_banner(1)],
        minimised: true,
      );
      expect(offers.fetchedSections, [AppBannerSection.b]);
      expect(find.text('Explore'), findsNothing);
    });

    testWidgets('at reached destination', (tester) async {
      await _pumpSheet(tester, state: PassengerState.reachedDestination, banners: [_banner(1)]);
      expect(find.text('Explore'), findsNothing);
    });
  });

  testWidgets('RIDE-003 no section B banners: no Explore heading', (tester) async {
    await _pumpSheet(tester, state: PassengerState.waitingForDriver);
    expect(find.text('Explore'), findsNothing);
    expect(find.text('Help'), findsOneWidget);
  });

  group('RIDE-004 loadRideBanners', () {
    late _FakeOffersController offers;

    setUp(() => offers = _FakeOffersController());

    test('fetches once per ride id', () async {
      offers.sectionB = [_banner(1)];
      await offers.loadRideBanners('ride-1');
      await offers.loadRideBanners('ride-1');
      expect(offers.fetchedSections, [AppBannerSection.b]);
      expect(offers.rideBanners.map((b) => b.id), ['r1']);

      offers.sectionB = [_banner(2)];
      await offers.loadRideBanners('ride-2');
      expect(offers.fetchedSections, hasLength(2));
      expect(offers.rideBanners.map((b) => b.id), ['r2']);
    });

    test('ignores an empty ride id', () async {
      await offers.loadRideBanners('');
      expect(offers.fetchedSections, isEmpty);
    });

    test('drops a result that arrives after a new ride started', () async {
      offers.holdResponses = true;
      final first = offers.loadRideBanners('ride-1');
      final second = offers.loadRideBanners('ride-2');
      offers.pending[1].complete(_response([_banner(2)]));
      await second;
      offers.pending[0].complete(_response([_banner(1)]));
      await first;
      expect(offers.rideBanners.map((b) => b.id), ['r2']);
      expect(offers.isRideBannersLoading.value, isFalse);
    });

    test('retries the same ride after a failure', () async {
      offers.holdResponses = true;
      final failed = offers.loadRideBanners('ride-1');
      offers.pending[0].completeError(TimeoutException('synthetic'));
      await failed;
      expect(offers.isRideBannersLoading.value, isFalse);

      offers.holdResponses = false;
      offers.sectionB = [_banner(1)];
      await offers.loadRideBanners('ride-1');
      expect(offers.fetchedSections, hasLength(2));
      expect(offers.rideBanners.map((b) => b.id), ['r1']);
    });
  });

  group('RIDE-007 banners use the drop location', () {
    test('sends the drop point, not the current position', () async {
      final offers = _FakeOffersController()..fix = _currentFix;
      await offers.loadRideBanners('ride-1', dropLat: _dropLat, dropLong: _dropLong);
      expect(offers.queries, [_dropQuery]);
    });

    test('falls back to the current position when the ride has no drop', () async {
      final offers = _FakeOffersController()..fix = _currentFix;
      await offers.loadRideBanners('ride-1');
      expect(offers.queries, [_currentQuery]);
    });

    testWidgets('the sheet waits for the ride details, then sends the drop point', (tester) async {
      final (home, offers) = await _pumpSheet(
        tester,
        state: PassengerState.waitingForDriver,
        banners: [_banner(1)],
        detailsLoaded: false,
      );
      expect(offers.queries, isEmpty);

      home.rideDrop.value = (rideId: 'ride-1', lat: _dropLat, long: _dropLong);
      await tester.pump();
      expect(offers.queries, [_dropQuery]);
    });

    testWidgets('a drop point from an earlier ride is ignored', (tester) async {
      final (home, offers) = await _pumpSheet(
        tester,
        state: PassengerState.waitingForDriver,
        detailsLoaded: false,
      );
      home.rideDrop.value = (rideId: 'ride-0', lat: 1.0, long: 2.0);
      await tester.pump();
      expect(offers.queries, isEmpty);
    });
  });
}
