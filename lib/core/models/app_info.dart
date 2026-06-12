import 'dart:typed_data';

class AppInfo {
  final String name;
  final String packageName;
  final String firstLetter;

  int usageCount;
  bool favorite;

  Uint8List? iconBytes;

  AppInfo({
    required this.name,
    required this.packageName,
    required this.firstLetter,
    this.usageCount = 0,
    this.favorite = false,
    this.iconBytes,
  });

  factory AppInfo.fromMap(Map<String, dynamic> map) {
    return AppInfo(
      name: map["name"] ?? "",
      packageName: map["package"] ?? "",
      firstLetter: map["firstLetter"] ?? "#",
    );
  }
}
