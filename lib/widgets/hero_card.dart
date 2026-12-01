import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/catalog_controller.dart';
import '../theme/app_theme.dart';
import 'car_viewer.dart';
import 'favorite_button.dart';

class HeroCard extends StatelessWidget {
  const HeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogController>();
    final car = state.selected;
    final position = (state.selectedIndex + 1).toString().padLeft(2, '0');
    final count = state.cars.length.toString().padLeft(2, '0');
    final panelColor = Color.alphaBlend(car.color.withAlpha(34), VeloceTheme.surface);
    return Card(
      key: const ValueKey('hero-card'),
      margin: EdgeInsets.zero,
      elevation: 0,
      color: panelColor,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: car.color.withAlpha(72)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(.50, -.17),
                  radius: 1.02,
                  colors: [
                    Color.alphaBlend(car.color.withAlpha(81), const Color(0xFF14151B)),
                    Color.alphaBlend(car.color.withAlpha(15), const Color(0xFF14151B)),
                    const Color(0xFF15161B),
                  ],
                  stops: const [0, .56, 1],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(17, 17, 15, 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(width: 7, height: 7,
                                decoration: BoxDecoration(color: car.color, shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Expanded(child: Text('SHOWCASE  /  $position — $count',
                                style: TextStyle(fontSize: 10, letterSpacing: 1.1,
                                  fontWeight: FontWeight.w700, color: car.color),
                              )),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(car.name, key: const ValueKey('hero-car-name'),
                            style: const TextStyle(fontSize: 27, height: 1.08,
                              letterSpacing: -.7, fontWeight: FontWeight.w700, color: VeloceTheme.text)),
                          const SizedBox(height: 4),
                          Text('${car.brand}  •  ${car.category.label}  •  ${car.year}',
                            style: const TextStyle(fontSize: 11, color: VeloceTheme.muted, height: 1.4)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    FavoriteButton(
                      key: const ValueKey('hero-favorite'),
                      active: state.isFavorite(car.id),
                      carName: car.displayName,
                      color: car.color,
                      onPressed: () => state.toggleFavorite(car.id),
                    ),
                  ],
                ),
              ),
              CarViewer(car: car),
              const SizedBox(height: 13),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: const Color(0xFF0C0D10).withAlpha(138),
                    border: Border.all(color: Colors.white.withAlpha(17)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _Metric(icon: Icons.bolt_rounded,
                        label: 'Tenaga', value: car.power, accent: car.color)),
                      const _MetricDivider(),
                      Expanded(child: _Metric(icon: Icons.timer_outlined,
                        label: '0–100 km/j', value: car.acceleration, accent: car.color)),
                      const _MetricDivider(),
                      Expanded(child: _Metric(icon: Icons.speed_rounded,
                        label: 'Kecepatan', value: car.topSpeed, accent: car.color)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(17, 12, 17, 15),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: Text(car.tagline,
                      style: const TextStyle(fontSize: 11, height: 1.3, color: VeloceTheme.muted))),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Harga simulasi', style: TextStyle(fontSize: 9, color: VeloceTheme.muted)),
                        const SizedBox(height: 2),
                        Text(car.priceLabel, style: TextStyle(color: car.color,
                          fontWeight: FontWeight.w700, fontSize: 17, letterSpacing: -.4)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value, required this.accent});
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: accent),
        const SizedBox(height: 4),
        Text(value, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
            color: VeloceTheme.text, height: 1.2)),
        const SizedBox(height: 3),
        Text(label, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 9.5, height: 1.2, color: VeloceTheme.muted)),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();
  @override
  Widget build(BuildContext context) => Container(
    width: 1, height: 42, margin: const EdgeInsets.only(top: 6),
    color: Colors.white.withAlpha(17),
  );
}
