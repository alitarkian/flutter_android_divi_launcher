import 'dart:typed_data';

class IconCache {
  IconCache._();

  static final IconCache instance = IconCache._();

  final Map<String, Uint8List> _cache = {};

  Uint8List? get(String packageName) {
    return _cache[packageName];
  }

  void put(String packageName, Uint8List bytes) {
    _cache[packageName] = bytes;
  }

  bool contains(String packageName) {
    return _cache.containsKey(packageName);
  }
}
