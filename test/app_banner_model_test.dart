import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:waiver_user/backend/model/app_banner/app_banner_model.dart';
import 'package:waiver_user/controller/home/home_offers_controller.dart';

// Synthetic payloads shaped like the Swagger examples for
// GET /api/v1/customer/app-banners/.
Map<String, dynamic> _banner({
  required String id,
  String section = 'A',
  int slot = 1,
  String imageUrl = 'https://example.test/media/app_banners/a.png',
  String image = '/media/app_banners/a.png',
  bool? isActive,
}) =>
    {
      'id': id,
      'section': section,
      'slot': slot,
      'location': 1,
      'location_name': 'testcity',
      'image': image,
      'image_url': imageUrl,
      if (isActive != null) 'is_active': isActive,
    };

void main() {
  group('AppBannersResponseModel', () {
    test('BANNER-001 parses both-sections shape and sorts by slot', () {
      final body = jsonEncode({
        'status': 200,
        'message': 'ok',
        'data': {
          'location': {'id': 1, 'name': 'testcity'},
          'section_a': [_banner(id: 'b', slot: 2), _banner(id: 'a', slot: 1)],
          'section_b': [_banner(id: 'c', section: 'B')],
        },
      });

      final model = appBannersResponseModelFromJson(body);

      expect(model.status, 200);
      expect(model.data.location?.id, 1);
      expect(model.data.location?.name, 'testcity');
      expect(model.data.sectionA.map((b) => b.id), ['a', 'b']);
      expect(model.data.sectionB.single.section, AppBannerSection.b);
    });

    test('BANNER-002 parses single-section shape into the right list', () {
      final a = appBannersResponseModelFromJson(jsonEncode({
        'status': 200,
        'message': 'ok',
        'data': {
          'location': {'id': 1, 'name': 'testcity'},
          'section': 'A',
          'banners': [_banner(id: 'x')],
        },
      }));
      expect(a.data.sectionA.single.id, 'x');
      expect(a.data.sectionB, isEmpty);

      final b = appBannersResponseModelFromJson(jsonEncode({
        'status': 200,
        'message': 'ok',
        'data': {
          'section': 'B',
          'banners': [_banner(id: 'y', section: 'B')]
        },
      }));
      expect(b.data.sectionA, isEmpty);
      expect(b.data.sectionB.single.id, 'y');
    });

    test('BANNER-003 tolerates missing/empty data and bad items', () {
      final empty = appBannersResponseModelFromJson('{"status":200,"message":"ok","data":{}}');
      expect(empty.data.sectionA, isEmpty);

      final noData = appBannersResponseModelFromJson('{"status":200,"message":"ok"}');
      expect(noData.data.sectionA, isEmpty);

      final mixed = appBannersResponseModelFromJson(jsonEncode({
        'status': 200,
        'message': 'ok',
        'data': {
          'section_a': ['junk', 5, _banner(id: 'ok'), _banner(id: 'off', isActive: false)],
        },
      }));
      expect(mixed.data.sectionA.map((b) => b.id), ['ok']);
    });

    test('BANNER-004 displayUrl prefers absolute image_url, else resolves image', () {
      final abs = AppBanner.fromJson(_banner(id: '1'));
      expect(abs.displayUrl, 'https://example.test/media/app_banners/a.png');

      final rel = AppBanner.fromJson(_banner(id: '2', imageUrl: ''));
      expect(rel.displayUrl, endsWith('/media/app_banners/a.png'));
      expect(rel.displayUrl, startsWith('http'));

      final none = AppBanner.fromJson(_banner(id: '3', imageUrl: '', image: ''));
      expect(none.displayUrl, isEmpty);
    });

    test('BANNER-005 numeric fields accept strings', () {
      final b = AppBanner.fromJson({..._banner(id: '1'), 'slot': '3', 'location': '7'});
      expect(b.slot, 3);
      expect(b.locationId, 7);
    });

    test('BANNER-007 parses redirect_url; empty or missing means no link', () {
      final linked =
          AppBanner.fromJson({..._banner(id: '1'), 'redirect_url': ' https://example.test/offer?id=1 '});
      expect(linked.redirectUrl, 'https://example.test/offer?id=1');
      expect(linked.redirectUri, Uri.parse('https://example.test/offer?id=1'));

      expect(AppBanner.fromJson({..._banner(id: '2'), 'redirect_url': ''}).redirectUri, isNull);
      expect(AppBanner.fromJson({..._banner(id: '3'), 'redirect_url': null}).redirectUri, isNull);
      expect(AppBanner.fromJson(_banner(id: '4')).redirectUri, isNull);
    });

    test('BANNER-008 redirectUri allows only absolute http/https links', () {
      Uri? uriFor(String url) =>
          AppBanner.fromJson({..._banner(id: 'x'), 'redirect_url': url}).redirectUri;

      expect(uriFor('http://example.test/a'), isNotNull);
      expect(uriFor('HTTPS://example.test/a'), isNotNull);
      expect(uriFor('javascript:alert(1)'), isNull);
      expect(uriFor('intent://scan/#Intent;scheme=zxing;end'), isNull);
      expect(uriFor('file:///data/local/x'), isNull);
      expect(uriFor('/relative/path'), isNull);
      expect(uriFor('https://'), isNull);
      expect(uriFor('not a url'), isNull);
      expect(uriFor('https://example.test/${'a' * AppBanner.maxRedirectUrlLength}'), isNull);
    });
  });

  group('HomeOffersController.formatFirstName', () {
    test('BANNER-006 title-cases the first word', () {
      expect(HomeOffersController.formatFirstName('TEST USER'), 'Test');
      expect(HomeOffersController.formatFirstName('  sam  '), 'Sam');
      expect(HomeOffersController.formatFirstName(''), '');
      expect(HomeOffersController.formatFirstName(null), '');
    });
  });
}
