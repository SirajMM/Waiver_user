import 'dart:convert';

import 'package:waiver_user/backend/api/endpoints/urls.dart';

/// Parses the raw body of `GET /api/v1/customer/app-banners/`.
AppBannersResponseModel appBannersResponseModelFromJson(String str) =>
    AppBannersResponseModel.fromJson(json.decode(str) as Map<String, dynamic>);

/// Banner placement as defined by the backend (`AppBannerSectionEnum`).
enum AppBannerSection {
  /// Home page banners.
  a('A'),

  /// Secondary page banners.
  b('B');

  const AppBannerSection(this.code);

  /// Value sent to and received from the API.
  final String code;

  /// Maps an API code to a section; returns null for unknown values.
  static AppBannerSection? fromCode(Object? code) {
    for (final section in values) {
      if (section.code == code) return section;
    }
    return null;
  }
}

/// Envelope returned by the customer app-banners endpoint.
class AppBannersResponseModel {
  final int status;
  final String message;
  final AppBannersData data;

  const AppBannersResponseModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory AppBannersResponseModel.fromJson(Map<String, dynamic> json) => AppBannersResponseModel(
        status: _asInt(json['status']) ?? 0,
        message: json['message']?.toString() ?? '',
        data: json['data'] is Map<String, dynamic>
            ? AppBannersData.fromJson(json['data'] as Map<String, dynamic>)
            : const AppBannersData(),
      );
}

/// Banners for the user's resolved work location.
///
/// The API answers in two shapes:
/// * no `section` query → `{location, section_a: [...], section_b: [...]}`
/// * `section=A|B`     → `{location, section: "A", banners: [...]}`
/// Both are normalised into [sectionA] / [sectionB], sorted by slot.
class AppBannersData {
  final BannerLocation? location;
  final List<AppBanner> sectionA;
  final List<AppBanner> sectionB;

  const AppBannersData({
    this.location,
    this.sectionA = const [],
    this.sectionB = const [],
  });

  factory AppBannersData.fromJson(Map<String, dynamic> json) {
    final location = json['location'] is Map<String, dynamic>
        ? BannerLocation.fromJson(json['location'] as Map<String, dynamic>)
        : null;

    if (json.containsKey('banners')) {
      final banners = _parseBanners(json['banners']);
      final section = AppBannerSection.fromCode(json['section']);
      return AppBannersData(
        location: location,
        sectionA: section == AppBannerSection.b ? const [] : banners,
        sectionB: section == AppBannerSection.b ? banners : const [],
      );
    }

    return AppBannersData(
      location: location,
      sectionA: _parseBanners(json['section_a']),
      sectionB: _parseBanners(json['section_b']),
    );
  }

  static List<AppBanner> _parseBanners(Object? raw) {
    if (raw is! List) return const [];
    final banners = raw
        .whereType<Map<String, dynamic>>()
        .map(AppBanner.fromJson)
        .where((b) => b.isActive && b.displayUrl.isNotEmpty)
        .toList()
      ..sort((a, b) => a.slot.compareTo(b.slot));
    return List.unmodifiable(banners);
  }
}

/// The WorkLocation the backend matched the request to.
class BannerLocation {
  final int? id;
  final String name;

  const BannerLocation({this.id, required this.name});

  factory BannerLocation.fromJson(Map<String, dynamic> json) => BannerLocation(
        id: _asInt(json['id']),
        name: json['name']?.toString() ?? '',
      );
}

/// A single promotional banner (`AppBanner` schema).
class AppBanner {
  final String id;
  final AppBannerSection? section;
  final int slot;
  final int? locationId;
  final String locationName;

  /// Relative media path, e.g. `/media/app_banners/x.png`.
  final String image;

  /// Absolute URL built by the backend.
  final String imageUrl;

  /// Not sent by the customer endpoint today; defaults to true when absent.
  final bool isActive;

  /// Raw `redirect_url` from the backend; empty when the banner has no link.
  /// Use [redirectUri], which validates it, before opening anything.
  final String redirectUrl;

  /// Longest link we will open; anything longer is treated as bad data.
  static const int maxRedirectUrlLength = 2048;

  const AppBanner({
    required this.id,
    required this.section,
    required this.slot,
    required this.locationId,
    required this.locationName,
    required this.image,
    required this.imageUrl,
    this.isActive = true,
    this.redirectUrl = '',
  });

  factory AppBanner.fromJson(Map<String, dynamic> json) => AppBanner(
        id: json['id']?.toString() ?? '',
        section: AppBannerSection.fromCode(json['section']),
        slot: _asInt(json['slot']) ?? 0,
        locationId: _asInt(json['location']),
        locationName: json['location_name']?.toString() ?? '',
        image: json['image']?.toString() ?? '',
        imageUrl: json['image_url']?.toString() ?? '',
        isActive: json['is_active'] is bool ? json['is_active'] as bool : true,
        redirectUrl: json['redirect_url']?.toString().trim() ?? '',
      );

  /// The link to open on tap, or null when there is none or it is unsafe.
  ///
  /// Only absolute `http`/`https` URLs with a host are allowed, so banner data
  /// can never trigger `intent:`, `javascript:`, `file:` or similar schemes.
  Uri? get redirectUri {
    if (redirectUrl.isEmpty || redirectUrl.length > maxRedirectUrlLength) return null;
    final uri = Uri.tryParse(redirectUrl);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'http' || scheme == 'https' ? uri : null;
  }

  /// URL to load: prefers the absolute [imageUrl], falls back to [image]
  /// resolved against the media host.
  String get displayUrl {
    if (imageUrl.startsWith('http')) return imageUrl;
    if (image.startsWith('http')) return image;
    if (image.isEmpty) return '';
    final path = image.startsWith('/') ? image : '/$image';
    return '${AppUrls.baseUrlForImage}$path';
  }
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
