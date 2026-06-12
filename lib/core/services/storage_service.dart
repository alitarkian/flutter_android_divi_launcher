import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  Future<int> getUsage(String packageName) async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt("usage_$packageName") ?? 0;
  }

  Future<void> incrementUsage(String packageName) async {
    final prefs = await SharedPreferences.getInstance();

    final current = prefs.getInt("usage_$packageName") ?? 0;

    await prefs.setInt("usage_$packageName", current + 1);
  }

  Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList("favorites") ?? [];
  }

  Future<void> toggleFavorite(String packageName) async {
    final prefs = await SharedPreferences.getInstance();

    final list = prefs.getStringList("favorites") ?? [];

    if (list.contains(packageName)) {
      list.remove(packageName);
    } else {
      list.add(packageName);
    }

    await prefs.setStringList("favorites", list);
  }
}
