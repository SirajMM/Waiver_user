import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:waiver_user/backend/model/app_banner/app_banner_model.dart';
import 'package:waiver_user/controller/home/home_offers_controller.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

/// "Offers for you" header + horizontally paged banner cards.
///
/// Hides itself entirely when there is nothing to show (no banners or a
/// failed request), so the idle sheet never shows an empty state.
class OffersCarousel extends StatefulWidget {
  const OffersCarousel({super.key});

  @override
  State<OffersCarousel> createState() => _OffersCarouselState();
}

class _OffersCarouselState extends State<OffersCarousel> {
  // Design (375 wide): card 285 + 10 gap, row inset 15 on the left.
  static const double _cardWidth = 285;
  static const double _cardGap = 10;
  static const double _sideInset = 15;
  // Card aspect from the design: 560 x 230 px.
  static const double _cardAspect = 230 / 560;

  PageController? _pageController;
  double? _viewportFraction;

  PageController _controllerFor(double fraction) {
    if (_pageController == null || _viewportFraction != fraction) {
      final initialPage = _pageController?.hasClients == true ? _pageController!.page?.round() ?? 0 : 0;
      _pageController?.dispose();
      _pageController = PageController(viewportFraction: fraction, initialPage: initialPage);
      _viewportFraction = fraction;
    }
    return _pageController!;
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeOffersController>();

    return Obx(() {
      final banners = controller.banners;
      final loading = controller.isBannersLoading.value;
      if (banners.isEmpty && !loading) return const SizedBox.shrink();

      final cardHeight = (_cardWidth * _cardAspect).w;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: _sideInset.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Offers for you',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                ),
                if (banners.length > 1)
                  _PageDots(count: banners.length, current: controller.currentBannerIndex.value),
              ],
            ),
          ),
          SizedBox(height: 13.h),
          SizedBox(
            height: cardHeight,
            child: banners.isEmpty
                ? Padding(
                    padding: EdgeInsets.only(left: _sideInset.w),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _ShimmerCard(width: _cardWidth.w, height: cardHeight),
                    ),
                  )
                : LayoutBuilder(builder: (context, constraints) {
                    final available = constraints.maxWidth - _sideInset.w;
                    final fraction = ((_cardWidth + _cardGap).w / available).clamp(0.1, 1.0);
                    return Padding(
                      padding: EdgeInsets.only(left: _sideInset.w),
                      child: PageView.builder(
                        controller: _controllerFor(fraction),
                        padEnds: false,
                        clipBehavior: Clip.none,
                        itemCount: banners.length,
                        onPageChanged: (i) => controller.currentBannerIndex.value = i,
                        itemBuilder: (context, i) => Padding(
                          padding: EdgeInsets.only(right: _cardGap.w),
                          child: _BannerCard(banner: banners[i], height: cardHeight),
                        ),
                      ),
                    );
                  }),
          ),
        ],
      );
    });
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.height});

  final AppBanner banner;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Offer ${banner.slot}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: ColoredBox(
          color: AppColors.black10,
          child: Image.network(
            banner.displayUrl,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : _ShimmerCard(width: double.infinity, height: height, radius: 0),
            errorBuilder: (context, error, stack) => Center(
              child: Icon(Icons.image_not_supported_outlined, color: AppColors.grey122),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({required this.width, required this.height, this.radius});

  final double width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.black.withValues(alpha: .12),
      highlightColor: AppColors.white.withValues(alpha: .5),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.circular(radius ?? 16.r),
        ),
      ),
    );
  }
}

/// Pill-style indicator: active page is a 15x5 black pill, others 5x5 dots.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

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
              color: active ? AppColors.black : AppColors.black.withValues(alpha: .3),
              borderRadius: BorderRadius.circular(5.w),
            ),
          );
        }),
      ),
    );
  }
}
