import 'dart:typed_data';

import 'package:flutter/material.dart';

class AppIcon extends StatelessWidget {
  final Uint8List? bytes;

  const AppIcon({super.key, required this.bytes});

  @override
  Widget build(BuildContext context) {
    if (bytes == null) {
      return Container(
        width: 52,
        height: 52,

        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(14),
        ),

        child: const Icon(Icons.apps, color: Colors.white),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),

      child: Image.memory(
        bytes!,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      ),
    );
  }
}
