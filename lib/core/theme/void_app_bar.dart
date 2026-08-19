import 'package:flutter/material.dart';

class VoidAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final double progress;
  final VoidCallback? onMenuPressed;

  const VoidAppBar({
    super.key,
    required this.title,
    required this.progress,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white, size: 20),
                    onPressed: onMenuPressed ?? () => Scaffold.of(context).openDrawer(),
                  ),
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(width: 48), // Spacer to balance menu icon
                ],
              ),
            ),
            // Thin Global Progress Bar
            Stack(
              children: [
                Container(
                  height: 1,
                  width: double.infinity,
                  color: Colors.white.withOpacity(0.05),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  height: 1,
                  width: MediaQuery.of(context).size.width * progress.clamp(0.0, 1.0),
                  color: Colors.white.withOpacity(0.8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
