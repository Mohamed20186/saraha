import 'package:flutter/material.dart';

import '../network/image_url.dart';
import '../theme/app_colors.dart';

/// Round avatar with the brand ring; falls back to the first letter on the
/// brand gradient (same as the web Avatar).
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 72,
  });

  final String name;
  final String? image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = absoluteUrl(image);
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
            color: AppColors.brand500.withValues(alpha: 0.3), width: 2),
      ),
      child: ClipOval(
        child: url != null
            ? Image.network(
                url,
                fit: BoxFit.cover,
                // Decode near the display size instead of the full upload.
                cacheWidth: (size * 3).round(),
                cacheHeight: (size * 3).round(),
                errorBuilder: (_, __, ___) => _fallback(initial),
              )
            : _fallback(initial),
      ),
    );
  }

  Widget _fallback(String initial) => Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(gradient: AppColors.markGradient),
        child: Text(
          initial,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}
