import 'package:flutter/material.dart';
import 'lazy_app_icon.dart';

class AppTile extends StatelessWidget {
  final String title;
  final bool favorite;
  final VoidCallback onTap;
  final String packageName;

  const AppTile({
    super.key,
    required this.title,
    required this.onTap,
    required this.favorite,
    required this.packageName,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(16),

      child: SizedBox(
        height: 68,

        child: Row(
          children: [
            const SizedBox(width: 16),

            LazyAppIcon(packageName: packageName),

            const SizedBox(width: 16),

            Expanded(
              child: Text(
                title,

                maxLines: 1,

                overflow: TextOverflow.ellipsis,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            if (favorite)
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Icon(Icons.star, color: Colors.amber, size: 18),
              ),
          ],
        ),
      ),
    );
  }
}
