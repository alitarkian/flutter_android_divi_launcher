import 'package:flutter/material.dart';

class NiagaraSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const NiagaraSearchBar({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,

      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),

      child: TextField(
        onChanged: onChanged,

        style: const TextStyle(color: Colors.white),

        decoration: const InputDecoration(
          border: InputBorder.none,

          prefixIcon: Icon(Icons.search, color: Colors.white54),

          hintText: "Search apps",

          hintStyle: TextStyle(color: Colors.white54),
        ),
      ),
    );
  }
}
