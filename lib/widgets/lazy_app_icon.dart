import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/services/app_service.dart';
import '../core/services/icon_cache.dart';
import 'app_icon.dart';

class LazyAppIcon extends StatefulWidget {
  final String packageName;

  const LazyAppIcon({super.key, required this.packageName});

  @override
  State<LazyAppIcon> createState() => _LazyAppIconState();
}

class _LazyAppIconState extends State<LazyAppIcon> {
  Uint8List? bytes;

  @override
  void initState() {
    super.initState();

    load();
  }

  Future<void> load() async {
    final cache = IconCache.instance;

    if (cache.contains(widget.packageName)) {
      setState(() {
        bytes = cache.get(widget.packageName);
      });

      return;
    }

    final icon = await AppService().getIcon(widget.packageName);

    if (icon == null) return;

    cache.put(widget.packageName, icon);

    if (!mounted) return;

    setState(() {
      bytes = icon;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppIcon(bytes: bytes);
  }
}
