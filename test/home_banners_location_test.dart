import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:waiver_user/backend/model/app_banner/app_banner_model.dart';
import 'package:waiver_user/controller/home/home_offers_controller.dart';

/// Offers controller with a settable location and no network: records the
/// query of every home banner request. Responses can be held open.
class _FakeOffersController extends HomeOffersController {
  LocationData? fix;
  final List<Map<String, String>> queries = [];
  final List<Completer<AppBannersResponseModel>> pending = [];
  bool holdResponses = false;

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  LocationData? currentLocation() => fix;

  @override
  Future<AppBannersResponseModel> fetchBanners(
    AppBannerSection section,
    Map<String, String> query,
  ) {
    queries.add(query);
    if (holdResponses) {
      final completer = Completer<AppBannersResponseModel>();
      pending.add(completer);
      return completer.future;
    }
    return Future.value(_empty);
  }
}

const _empty = AppBannersResponseModel(status: 200, message: 'ok', data: AppBannersData());

// Synthetic coordinates, not a real user's position.
final _fix = LocationData.fromMap({'latitude': 10.5, 'longitude': 76.25});

void main() {
  late _FakeOffersController offers;

  setUp(() => offers = Get.put<HomeOffersController>(_FakeOffersController()) as _FakeOffersController);
  tearDown(Get.reset);

  group('HOME-BANNER-LOC home banners wait for a location fix', () {
    testWidgets('HOME-BANNER-LOC-001 loads at once with lat/long when a fix exists', (tester) async {
      offers.fix = _fix;
      offers.loadBannersWhenLocated();
      await tester.pump();
      expect(offers.queries, [
        {'lat': '10.500000', 'long': '76.250000'},
      ]);
    });

    testWidgets('HOME-BANNER-LOC-002 no fix: sends nothing until the fix arrives', (tester) async {
      offers.loadBannersWhenLocated();
      await tester.pump(const Duration(seconds: 3));
      expect(offers.queries, isEmpty);

      offers.fix = _fix;
      offers.onLocationAvailable();
      await tester.pump();
      expect(offers.queries, [
        {'lat': '10.500000', 'long': '76.250000'},
      ]);

      // Later fixes and the old fallback timer do not fetch again.
      offers.onLocationAvailable();
      await tester.pump(HomeOffersController.locationWaitLimit);
      expect(offers.queries, hasLength(1));
    });

    testWidgets('HOME-BANNER-LOC-003 no fix in time: falls back, then reloads with the fix',
        (tester) async {
      offers.loadBannersWhenLocated();
      await tester.pump(HomeOffersController.locationWaitLimit);
      expect(offers.queries, [<String, String>{}]);

      offers.fix = _fix;
      offers.onLocationAvailable();
      await tester.pump();
      expect(offers.queries.last, {'lat': '10.500000', 'long': '76.250000'});
      expect(offers.queries, hasLength(2));
    });

    testWidgets('HOME-BANNER-LOC-004 fix during the fallback request: reloads after it', (tester) async {
      offers.holdResponses = true;
      offers.loadBannersWhenLocated();
      await tester.pump(HomeOffersController.locationWaitLimit);
      expect(offers.queries, hasLength(1));

      offers.fix = _fix;
      offers.onLocationAvailable();
      expect(offers.queries, hasLength(1)); // waits for the request in flight

      offers.holdResponses = false;
      offers.pending.single.complete(_empty);
      await tester.pump();
      expect(offers.queries.last, {'lat': '10.500000', 'long': '76.250000'});
    });

    testWidgets('HOME-BANNER-LOC-005 a call without a usable fix is ignored', (tester) async {
      offers.onLocationAvailable();
      await tester.pump();
      expect(offers.queries, isEmpty);
    });
  });
}
