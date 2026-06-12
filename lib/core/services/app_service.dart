import 'package:flutter/services.dart';
import '../models/app_info.dart';
import 'dart:typed_data';

class AppService {
  static const _channel = MethodChannel("launcher/channel");

  Future<List<AppInfo>> getApps() async {
    final result = await _channel.invokeMethod("getApps");

    return (result as List)
        .map((e) => AppInfo.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> launch(String packageName) async {
    await _channel.invokeMethod("launchApp", {"package": packageName});
  }

  Future<Uint8List?> getIcon(String packageName) async {
    final result = await _channel.invokeMethod("getIcon", {
      "package": packageName,
    });

    if (result == null) {
      return null;
    }

    return Uint8List.fromList(List<int>.from(result));
  }
}
