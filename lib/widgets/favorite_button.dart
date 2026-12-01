import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.active,
    required this.onPressed,
    required this.carName,
    this.color = VeloceTheme.primary,
  });

  final bool active;
  final VoidCallback onPressed;
  final String carName;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: active ? 'Hapus $carName dari favorit' : 'Favoritkan $carName',
      isSelected: active,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: active ? color.withAlpha(28) : const Color(0xFF26282F),
        foregroundColor: active ? color : VeloceTheme.text,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      icon: Icon(active ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 19),
    );
  }
}
