import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:waiver_user/backend/model/app_banner/app_banner_model.dart';
import 'package:waiver_user/controller/home/home_offers_controller.dart';
import 'package:waiver_user/view/home/widgets/offers_carousel.dart';

/// Skips the real onInit (profile + banner network calls, local storage) and
/// records link taps instead of launching a browser.
class _FakeOffersController extends HomeOffersController {
  final List<AppBanner> opened = [];

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> openBanner(AppBanner banner) async => opened.add(banner);
}

// Synthetic banners. Empty image URLs keep the tests off the network and the
// disk cache; the card then shows its error icon, which is fine here.
AppBanner _banner(int slot, {String redirectUrl = ''}) => AppBanner(
      id: 'b$slot',
      section: AppBannerSection.a,
      slot: slot,
      locationId: 1,
      locationName: 'testcity',
      image: '',
      imageUrl: '',
      redirectUrl: redirectUrl,
    );

Future<_FakeOffersController> _pump(WidgetTester tester, List<AppBanner> banners) async {
  final controller = Get.put<HomeOffersController>(_FakeOffersController()) as _FakeOffersController;
  controller.banners.assignAll(banners);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => const MaterialApp(home: Scaffold(body: OffersCarousel())),
    ),
  );
  await tester.pump(); // post-frame callback starts the auto-slide timer
  return controller;
}

Future<void> _waitOneSlide(WidgetTester tester) async {
  await tester.pump(OffersCarousel.autoSlideInterval);
  await tester.pump(const Duration(milliseconds: 600)); // slide animation
}

void main() {
  tearDown(Get.reset);

  testWidgets('HOME-008 auto-slides every 5 s and loops from last to first', (tester) async {
    final c = await _pump(tester, [_banner(1), _banner(2), _banner(3)]);
    expect(c.currentBannerIndex.value, 0);

    await tester.pump(const Duration(seconds: 4));
    expect(c.currentBannerIndex.value, 0, reason: 'must not move before 5 s');

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
    expect(c.currentBannerIndex.value, 1);

    await _waitOneSlide(tester);
    expect(c.currentBannerIndex.value, 2);

    await _waitOneSlide(tester);
    expect(c.currentBannerIndex.value, 0, reason: 'loops forward to the first banner');
  });

  testWidgets('HOME-009 holding a banner pauses auto-slide; restarts 5 s after release', (tester) async {
    final c = await _pump(tester, [_banner(1), _banner(2), _banner(3)]);

    final gesture = await tester.startGesture(tester.getCenter(find.byType(PageView)));
    await tester.pump(const Duration(seconds: 12));
    expect(c.currentBannerIndex.value, 0, reason: 'no auto-scroll while held');

    await gesture.up();
    await tester.pump(const Duration(seconds: 4));
    expect(c.currentBannerIndex.value, 0, reason: 'countdown restarts on release');

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
    expect(c.currentBannerIndex.value, 1);
  });

  testWidgets('HOME-010 a single banner never auto-slides and shows no dots', (tester) async {
    final c = await _pump(tester, [_banner(1)]);
    await tester.pump(const Duration(seconds: 15));
    expect(c.currentBannerIndex.value, 0);
    expect(find.byType(AnimatedContainer), findsNothing);
  });

  testWidgets('HOME-011 tapping a banner with a link opens it; without a link does nothing',
      (tester) async {
    final c = await _pump(tester, [_banner(1, redirectUrl: 'https://example.test/offer')]);
    await tester.tap(find.byType(InkWell));
    expect(c.opened.single.slot, 1);

    // Unmount first so the next pump builds a fresh State bound to the new controller.
    await tester.pumpWidget(const SizedBox());
    Get.reset();
    final c2 = await _pump(tester, [_banner(1, redirectUrl: 'javascript:alert(1)')]);
    expect(find.byType(InkWell), findsNothing, reason: 'unsafe link is not tappable');
    expect(c2.opened, isEmpty);
  });

  testWidgets('HOME-012 hides when there are no banners and nothing is loading', (tester) async {
    await _pump(tester, []);
    expect(find.text('Explore'), findsNothing);
  });

  group('HOME-015 endless loop stays near the start', () {
    test('loopStartPage is a small multiple of the banner count', () {
      expect(loopStartPage(0), 0);
      expect(loopStartPage(1), 0);
      expect(loopStartPage(2), 50);
      expect(loopStartPage(3), 51);
      expect(loopStartPage(60), 60);
      for (var n = 2; n <= 20; n++) {
        expect(loopStartPage(n) % n, 0, reason: 'starts on the first banner for $n');
        expect(loopStartPage(n), lessThan(100));
      }
    });

    test('recentredPage leaves pages inside the band alone', () {
      expect(recentredPage(51, 3), isNull);
      expect(recentredPage(3, 3), isNull);
      expect(recentredPage(102, 3), isNull);
      expect(recentredPage(5, 1), isNull, reason: 'single banner never pages');
    });

    test('recentredPage jumps back to the same banner near the start', () {
      for (final page in [0, 1, 2, 103, 104, 105, 9000]) {
        final target = recentredPage(page, 3)!;
        expect(target % 3, page % 3, reason: 'same banner for page $page');
        expect(target, inInclusiveRange(51, 53));
      }
    });
  });

  testWidgets('HOME-016 PageView lays out at the loop start on common phone widths', (tester) async {
    // Same geometry as the carousel: 15 dp left inset, 285 dp card + 10 dp gap,
    // all scaled from the 375 dp design width.
    for (final screen in [320.0, 360.0, 375.0, 392.7, 411.43, 428.0, 600.0]) {
      final scale = screen / 375;
      final viewport = screen - 15 * scale;
      for (var count = 2; count <= 10; count++) {
        final controller = PageController(
          viewportFraction: (285 + 10) * scale / viewport,
          initialPage: loopStartPage(count),
        );
        await tester.pumpWidget(Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              key: ValueKey('$screen-$count'),
              width: viewport,
              height: 128,
              child: PageView.builder(
                controller: controller,
                padEnds: false,
                itemBuilder: (_, i) => Text('card ${i % count}'),
              ),
            ),
          ),
        ));
        expect(tester.takeException(), isNull, reason: 'screen $screen, $count banners');
        expect(find.text('card 0'), findsOneWidget, reason: 'first card painted');
        controller.dispose();
      }
    }
  });

  testWidgets('HOME-017 auto-slide keeps looping past the recentre point without errors',
      (tester) async {
    final c = await _pump(tester, [_banner(1), _banner(2), _banner(3)]);
    // Start page is 51; recentring kicks in after page 102, i.e. slide 52.
    // The timer is periodic, so step exactly 5 s per slide (4.4 s + the 0.6 s
    // animation pumps) or the test drifts behind the ticks.
    for (var slide = 1; slide <= 60; slide++) {
      await tester
          .pump(slide == 1 ? OffersCarousel.autoSlideInterval : const Duration(milliseconds: 4400));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'slide $slide');
      expect(c.currentBannerIndex.value, slide % 3, reason: 'slide $slide');
    }
  });
}
