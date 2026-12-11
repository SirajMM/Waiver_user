import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waiver_user/backend/model/app_banner/app_banner_model.dart';
import 'package:waiver_user/controller/home/home_offers_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

/// "Explore" header + horizontally paged banner cards.
///
/// Hides itself entirely when there is nothing to show (no banners or a
/// failed request), so the sheet never shows an empty state.
///
/// With more than one banner it auto-slides forward every [autoSlideInterval]
/// in an endless loop, pausing while a finger is on the carousel and while
/// the screen is covered by another route.
class OffersCarousel extends StatefulWidget {
  /// Home sheet carousel: section A banners on the yellow idle sheet.
  const OffersCarousel({super.key}) : _style = _CarouselStyle.home;

  /// Ride sheet carousel: section B banners for the current ride, as a wide
  /// 3:1 strip inside the sheet's padding, coloured like the sheet's text.
  /// Stays hidden while loading so the ride sheet does not jump.
  const OffersCarousel.ride({super.key}) : _style = _CarouselStyle.ride;

  final _CarouselStyle _style;

  /// Time each banner stays on screen before the carousel moves on.
  static const Duration autoSlideInterval = Duration(seconds: 5);

  @override
  State<OffersCarousel> createState() => _OffersCarouselState();
}

/// Layout and data source for one placement of the carousel.
enum _CarouselStyle {
  // Card aspect = the home artwork's (uploaded at 1785 x 1050 px), so the
  // whole image shows. The design's 560 x 230 card cut ~30% off its height.
  home(cardAspect: 1050 / 1785, sideInset: 15, topGap: 16, headerGap: 13, bottomGap: 0, isRide: false),
  // Same card as home (section B is uploaded at the same 1785 x 1050 size).
  // The ride sheet already pads its content by 20, so no extra inset. It sits
  // at the top of the sheet, right under the drag handle (which has its own
  // margin), so the space goes below it instead of above.
  ride(cardAspect: 1050 / 1785, sideInset: 0, topGap: 0, headerGap: 10, bottomGap: 10, isRide: true);

  const _CarouselStyle({
    required this.cardAspect,
    required this.sideInset,
    required this.topGap,
    required this.headerGap,
    required this.bottomGap,
    required this.isRide,
  });

  final double cardAspect;
  final double sideInset;
  final double topGap;
  final double headerGap;
  final double bottomGap;
  final bool isRide;
}

class _OffersCarouselState extends State<OffersCarousel> {
  // Design (375 wide): card 285 + 10 gap.
  static const double _cardWidth = 285;
  static const double _cardGap = 10;
  // Endless paging starts about this many pages in, so the user can also swipe
  // back. Keep it small: at a huge index (the old count x 1000, ~970k px) float
  // rounding fails Flutter's sliver precision assert, the page sliver is never
  // laid out, and the cards stay blank. See [_recentreIfDrifted].
  static const int _loopStartPages = 50;
  static const Duration _slideDuration = Duration(milliseconds: 450);

  final HomeOffersController _controller = Get.find<HomeOffersController>();

  PageController? _pageController;
  double? _viewportFraction;
  int _pagedCount = 0;

  Timer? _autoSlideTimer;
  int _bannerCount = 0;
  int _pointersDown = 0;
  ValueListenable<TickerModeData>? _tickerMode;

  String? _precachedKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // TickerMode turns off when another route covers home; pause then.
    final tickerMode = TickerMode.getValuesNotifier(context);
    if (!identical(tickerMode, _tickerMode)) {
      _tickerMode?.removeListener(_restartAutoSlide);
      _tickerMode = tickerMode..addListener(_restartAutoSlide);
      _restartAutoSlide();
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _tickerMode?.removeListener(_restartAutoSlide);
    _pageController?.dispose();
    super.dispose();
  }

  bool get _canAutoSlide =>
      mounted && _bannerCount > 1 && _pointersDown == 0 && (_tickerMode?.value.enabled ?? true);

  /// Cancels any pending slide and, if allowed, starts a fresh 5 s countdown.
  void _restartAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = null;
    if (!_canAutoSlide) return;
    _autoSlideTimer = Timer.periodic(OffersCarousel.autoSlideInterval, (_) => _advance());
  }

  void _advance() {
    final pageController = _pageController;
    if (!_canAutoSlide || pageController == null || pageController.positions.length != 1) return;
    // `page` is null until the PageView has been laid out (e.g. while home is
    // still loading). `nextPage` would force-unwrap it and crash, so skip this
    // tick and try again on the next one.
    final page = pageController.page;
    if (page == null) return;
    pageController.animateToPage(page.round() + 1, duration: _slideDuration, curve: Curves.easeInOut);
  }

  void _onPointerDown(PointerDownEvent _) {
    _pointersDown++;
    _autoSlideTimer?.cancel(); // holding a banner stops auto-scroll
  }

  void _onPointerUp(PointerEvent _) {
    _pointersDown = math.max(0, _pointersDown - 1);
    _restartAutoSlide(); // full 5 s again after release
  }

  /// Keeps one controller per (viewport fraction, banner count). A new count
  /// re-centres the endless loop; a new fraction keeps the current page.
  PageController _controllerFor(double fraction, int count) {
    if (_pageController == null || _viewportFraction != fraction || _pagedCount != count) {
      final loopStart = loopStartPage(count);
      final keepPage = _pagedCount == count && _pageController?.hasClients == true;
      final initialPage = keepPage ? _pageController!.page?.round() ?? loopStart : loopStart;
      _pageController?.dispose();
      _pageController = PageController(viewportFraction: fraction, initialPage: initialPage);
      _viewportFraction = fraction;
      _pagedCount = count;
    }
    return _pageController!;
  }

  /// When auto-slide or swiping has carried the endless loop out of its band,
  /// jumps back to the same banner near the start once scrolling has stopped.
  /// The jump lands on an identical-looking page, so nothing visibly moves,
  /// and the scroll offset stays small enough to avoid float precision errors.
  bool _recentreIfDrifted(ScrollEndNotification notification) {
    final pageController = _pageController;
    if (notification.depth != 0 || pageController == null || pageController.positions.length != 1) {
      return false;
    }
    final page = pageController.page?.round();
    final target = page == null ? null : recentredPage(page, _pagedCount);
    if (target == null) return false;
    // Not inside the notification: the scroll position is still settling.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(pageController, _pageController) && pageController.hasClients) {
        pageController.jumpToPage(target);
      }
    });
    return false;
  }

  /// Starts downloading and decoding every banner as soon as the list
  /// arrives, so cards that are not on screen yet are ready when they slide in.
  void _precache(List<AppBanner> banners, int cacheWidth) {
    final key = '$cacheWidth|${banners.map((b) => b.displayUrl).join('|')}';
    if (key == _precachedKey) return;
    _precachedKey = key;
    for (final banner in banners) {
      if (banner.displayUrl.isEmpty) continue;
      precacheImage(
        bannerImageProvider(banner.displayUrl, cacheWidth),
        context,
        onError: (e, s) => log('Banner precache failed', error: e.runtimeType, stackTrace: s),
      );
    }
  }

  void _syncBannerCount(int count) {
    if (count == _bannerCount) return;
    _bannerCount = count;
    // Timer changes are side effects; keep them out of the build pass.
    WidgetsBinding.instance.addPostFrameCallback((_) => _restartAutoSlide());
  }

  _CarouselStyle get _style => widget._style;

  RxList<AppBanner> get _banners => _style.isRide ? _controller.rideBanners : _controller.banners;

  RxBool get _loading => _style.isRide ? _controller.isRideBannersLoading : _controller.isBannersLoading;

  RxInt get _currentIndex =>
      _style.isRide ? _controller.currentRideBannerIndex : _controller.currentBannerIndex;

  @override
  Widget build(BuildContext context) {
    // Home: black on the yellow sheet. Ride: whatever the sheet's text uses,
    // so it reads in both light and dark themes.
    final foreground =
        _style.isRide ? DefaultTextStyle.of(context).style.color ?? AppColors.black : AppColors.black;
    final sideInset = _style.sideInset.w;
    return Obx(() {
      final banners = _banners.toList(growable: false);
      // The ride sheet shows nothing until banners arrive (no section shimmer).
      final loading = !_style.isRide && _loading.value;
      final current = _currentIndex.value;
      _syncBannerCount(banners.length);
      if (banners.isEmpty && !loading) return const SizedBox.shrink();

      final cardWidth = _cardWidth.w;
      final cardHeight = (_cardWidth * _style.cardAspect).w;
      // Decode at the size actually drawn instead of the full upload size.
      final cacheWidth = (cardWidth * MediaQuery.devicePixelRatioOf(context)).round();
      if (banners.isNotEmpty) _precache(banners, cacheWidth);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: _style.isRide ? _style.topGap.sp : _style.topGap.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sideInset),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Explore',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ),
                if (banners.length > 1)
                  _PageDots(count: banners.length, current: current, color: foreground),
              ],
            ),
          ),
          SizedBox(height: _style.isRide ? _style.headerGap.sp : _style.headerGap.h),
          SizedBox(
            height: cardHeight,
            child: banners.isEmpty
                ? Padding(
                    padding: EdgeInsets.only(left: sideInset),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _ShimmerCard(width: cardWidth, height: cardHeight),
                    ),
                  )
                : LayoutBuilder(builder: (context, constraints) {
                    final available = constraints.maxWidth - sideInset;
                    final fraction = ((_cardWidth + _cardGap).w / available).clamp(0.1, 1.0);
                    final count = banners.length;
                    return Padding(
                      padding: EdgeInsets.only(left: sideInset),
                      child: Listener(
                        onPointerDown: _onPointerDown,
                        onPointerUp: _onPointerUp,
                        onPointerCancel: _onPointerUp,
                        child: NotificationListener<ScrollEndNotification>(
                          onNotification: _recentreIfDrifted,
                          child: PageView.builder(
                            controller: _controllerFor(fraction, count),
                            padEnds: false,
                            // Endless when there is something to loop through.
                            itemCount: count > 1 ? null : count,
                            onPageChanged: (i) => _currentIndex.value = i % count,
                            itemBuilder: (context, i) {
                              final banner = banners[i % count];
                              return Padding(
                                padding: EdgeInsets.only(right: _cardGap.w),
                                child: _BannerCard(
                                  banner: banner,
                                  image: bannerImageProvider(banner.displayUrl, cacheWidth),
                                  height: cardHeight,
                                  onTap: banner.redirectUri == null
                                      ? null
                                      : () => _controller.openBanner(banner),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  }),
          ),
          if (_style.bottomGap > 0) SizedBox(height: _style.bottomGap.sp),
        ],
      );
    });
  }
}

/// First page of the endless loop for [count] banners: a multiple of [count]
/// (so it shows the first banner) a little past 50, leaving room to swipe
/// back. A single banner (or none) does not loop and starts at 0.
@visibleForTesting
int loopStartPage(int count) {
  if (count < 2) return 0;
  return ((_OffersCarouselState._loopStartPages + count - 1) ~/ count) * count;
}

/// The page to jump to when [page] has drifted out of the loop's band
/// (before the first full loop, or past twice the start page), or null when
/// it is still inside. The target shows the same banner as [page].
@visibleForTesting
int? recentredPage(int page, int count) {
  if (count < 2) return null;
  final start = loopStartPage(count);
  if (page >= count && page <= start * 2) return null;
  return start + page % count;
}

/// The one image provider used for banners, by both precaching and the card.
///
/// Disk-cached (survives app restarts) and decoded at [cacheWidth] pixels.
/// Using the same provider in both places makes the card hit the in-memory
/// entry that precaching already filled.
@visibleForTesting
ImageProvider bannerImageProvider(String url, int cacheWidth) =>
    ResizeImage(CachedNetworkImageProvider(url), width: cacheWidth);

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.banner,
    required this.image,
    required this.height,
    this.onTap,
  });

  final AppBanner banner;
  final ImageProvider image;
  final double height;

  /// Null when the banner has no valid link; the card is then not tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      button: onTap != null,
      label: 'Offer ${banner.slot}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: ColoredBox(
          // Light backdrop: blends with the yellow sheet while loading and
          // behind images that don't fill the full card height.
          color: AppColors.white.withValues(alpha: .6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (banner.displayUrl.isNotEmpty)
                Image(
                  image: image,
                  height: height,
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  alignment: Alignment.center,
                  gaplessPlayback: true,
                  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                    // Already in memory (precached): show at once, no fade.
                    if (wasSynchronouslyLoaded) return child;
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: frame == null
                          ? _ShimmerCard(
                              key: const ValueKey('shimmer'),
                              width: double.infinity,
                              height: height,
                              radius: 0,
                            )
                          : KeyedSubtree(key: const ValueKey('image'), child: child),
                    );
                  },
                  errorBuilder: (context, error, stack) => const _ImageError(),
                )
              else
                const _ImageError(),
              if (onTap != null)
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onTap),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageError extends StatelessWidget {
  const _ImageError();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(Icons.image_not_supported_outlined, color: AppColors.grey122),
    );
  }
}

/// Light shimmer that reads well on the yellow home sheet.
class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({super.key, required this.width, required this.height, this.radius});

  final double width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.white.withValues(alpha: .45),
      highlightColor: AppColors.white.withValues(alpha: .9),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(radius ?? 16.r),
        ),
      ),
    );
  }
}

/// Pill-style indicator: active page is a 15x5 pill, others 5x5 dots at 30%.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current, required this.color});

  final int count;
  final int current;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (i) {
          final active = i == current;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: EdgeInsets.only(left: i == 0 ? 0 : 4.w),
            width: active ? 15.w : 5.w,
            height: 5.w,
            decoration: BoxDecoration(
              color: active ? color : color.withValues(alpha: .3),
              borderRadius: BorderRadius.circular(5.w),
            ),
          );
        }),
      ),
    );
  }
}
