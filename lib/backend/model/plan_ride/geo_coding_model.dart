import 'package:waiver_user/backend/model/home/home_model.dart'
    show AddressComponent;

class GeoCodingResponse {
  final List<GeocodingResult> results;
  final String status;

  GeoCodingResponse({
    required this.results,
    required this.status,
  });

  factory GeoCodingResponse.fromJson(Map<String, dynamic> json) {
    return GeoCodingResponse(
      results: ((json["results"] as List?) ?? const [])
          .map((e) => GeocodingResult.fromJson(e))
          .toList(),
      status: json["status"],
    );
  }
}

// Individual result
class GeocodingResult {
  final String formattedAddress;
  final Geometry geometry;
  final String placeId;
  final List<AddressComponent> addressComponents;

  GeocodingResult({
    required this.formattedAddress,
    required this.geometry,
    required this.placeId,
    this.addressComponents = const [],
  });

  /// State name (`administrative_area_level_1`), e.g. "Kerala".
  String? get state => addressComponents
      .where((c) => c.types?.contains('administrative_area_level_1') ?? false)
      .firstOrNull
      ?.longName;

  factory GeocodingResult.fromJson(Map<String, dynamic> json) {
    return GeocodingResult(
      formattedAddress: json["formatted_address"],
      geometry: Geometry.fromJson(json["geometry"]),
      placeId: json["place_id"],
      addressComponents: ((json["address_components"] as List?) ?? const [])
          .map((e) => AddressComponent.fromJson(e))
          .toList(),
    );
  }
}

// Geometry object
class Geometry {
  final Location location;

  Geometry({required this.location});

  factory Geometry.fromJson(Map<String, dynamic> json) {
    return Geometry(
      location: Location.fromJson(json["location"]),
    );
  }
}

// Lat/Lng location
class Location {
  final double lat;
  final double lng;

  Location({required this.lat, required this.lng});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: (json["lat"] as num).toDouble(),
      lng: (json["lng"] as num).toDouble(),
    );
  }
}
