import 'package:flutter/material.dart';

import '../models/car.dart';
import '../theme/app_theme.dart';
import 'favorite_button.dart';

class CarTile extends StatelessWidget {
  const CarTile({super.key, required this.car, required this.selected,
    required this.favorite, required this.onSelect, required this.onFavorite});
  final Car car;
  final bool selected;
  final bool favorite;
  final VoidCallback onSelect;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: VeloceTheme.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? car.color.withAlpha(140) : VeloceTheme.line),
      ),
      child: InkWell(
        key: ValueKey('select-${car.id}'),
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: LayoutBuilder(builder: (context, constraints) {
            final imageWidth = (constraints.maxWidth * .34).clamp(75.0, 145.0).toDouble();
            return Row(
              children: [
                Container(
                  width: imageWidth,
                  height: 82,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(radius: 1.04,
                      colors: [car.color.withAlpha(51), const Color(0xFF191A20)]),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Image.asset(car.frameAsset(0),
                    fit: BoxFit.contain, cacheWidth: 480,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const Icon(Icons.directions_car_outlined)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${car.brand}  /  ${car.category.label}',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: car.color)),
                      const SizedBox(height: 3),
                      Text(car.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, height: 1.2,
                          fontWeight: FontWeight.w700, color: VeloceTheme.text)),
                      const SizedBox(height: 5),
                      Text(car.priceLabel, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: VeloceTheme.muted)),
                      if (selected) ...[
                        const SizedBox(height: 4),
                        Text('Sedang ditampilkan', style: TextStyle(fontSize: 10, color: car.color)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                FavoriteButton(
                  key: ValueKey('favorite-${car.id}'),
                  active: favorite,
                  carName: car.displayName,
                  color: car.color,
                  onPressed: onFavorite,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
