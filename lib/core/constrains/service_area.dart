/// Defines where a pickup is allowed and the helpers used to enforce it.
///
/// Enforcement has two layers:
/// 1. Search: Google Autocomplete is restricted to [autocompleteRestriction], a rectangle
///    covering the whole service area, and suggestions that clearly name another state are hidden.
/// 2. Selection: the chosen place is geocoded by place_id and its
///    `administrative_area_level_1` is checked against [allowedStates]. This check is exact.
class ServiceArea {
  ServiceArea._();

  /// States/UTs where pickup is available, as returned by Google Geocoding (long_name).
  /// Puducherry covers Mahe (inside Kerala) and Puducherry/Karaikal (inside Tamil Nadu).
  /// Google now returns Kerala's official new name 'Keralam'; 'Kerala' is kept because older
  /// or cached Google data may still use it.
  static const Set<String> allowedStates = {
    'Kerala',
    'Keralam',
    'Tamil Nadu',
    'Karnataka',
    'Puducherry',
  };

  /// Human-readable list for messages.
  static const String allowedStatesLabel =
      'Kerala, Tamil Nadu, Karnataka and Puducherry';

  /// Bounding rectangle (south,west|north,east) that fully contains Kerala, Tamil Nadu,
  /// Karnataka and mainland Puducherry: lat 8.0–18.6, lng 74.0–80.5. It also overlaps small
  /// parts of neighbouring states; those are filtered out by [isPredictionAllowed] and
  /// [isStateAllowed].
  static const String autocompleteRestriction = 'rectangle:8.0,74.0|18.6,80.5';

  /// Other states/UTs that fall inside the rectangle above. Suggestions naming one of these
  /// are hidden from the list.
  static const Set<String> _blockedRegions = {
    'goa',
    'maharashtra',
    'andhra pradesh',
    'telangana',
    'lakshadweep',
  };

  static final Set<String> _allowedNormalized = {
    for (final s in allowedStates) _normalize(s),
    'tamilnadu',
    'pondicherry',
  };

  static String _normalize(String value) => value.trim().toLowerCase();

  /// Exact check against a Geocoding `administrative_area_level_1` long name.
  static bool isStateAllowed(String? state) =>
      state != null && _allowedNormalized.contains(_normalize(state));

  /// Lenient check used to filter the suggestion list.
  ///
  /// Keeps a suggestion if it names an allowed state, or if it names no state at all
  /// (shops, landmarks and streets often omit the state). Hides only suggestions that clearly
  /// belong to another state. Ambiguous ones are verified exactly on selection.
  static bool isPredictionAllowed(List<String> terms) {
    final normalized = terms.map(_normalize);
    if (normalized.any(_allowedNormalized.contains)) return true;
    return !normalized.any(_blockedRegions.contains);
  }
}
