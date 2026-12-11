import 'package:get_storage/get_storage.dart';

/// Port to the small key-value state the module keeps between launches (last
/// fetch time, last applied icon, last failed target).
abstract interface class AppIconStore {
  /// Reads an int, or null if missing or of another type.
  int? readInt(String key);

  /// Reads a string, or null if missing or of another type.
  String? readString(String key);

  /// Writes [value] under [key].
  Future<void> write(String key, Object value);

  /// Removes [key].
  Future<void> remove(String key);
}

/// [AppIconStore] over the app's default [GetStorage] box (already initialised
/// in `main.dart` before the manager starts).
class GetStorageAppIconStore implements AppIconStore {
  /// Creates the store. [box] is injectable for tests.
  GetStorageAppIconStore({GetStorage? box}) : _box = box ?? GetStorage();

  final GetStorage _box;

  @override
  int? readInt(String key) {
    final v = _box.read<Object?>(key);
    return v is int ? v : null;
  }

  @override
  String? readString(String key) {
    final v = _box.read<Object?>(key);
    return v is String ? v : null;
  }

  @override
  Future<void> write(String key, Object value) => _box.write(key, value);

  @override
  Future<void> remove(String key) => _box.remove(key);
}
