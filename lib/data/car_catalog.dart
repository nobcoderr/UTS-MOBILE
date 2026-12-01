import 'package:flutter/material.dart';

import '../models/car.dart';

/// Local dummy names, categories, specifications, and prices for the catalog.
/// All four color variants use the same attributed Ferrari 458 Italia base mesh.
abstract final class CarCatalog {
  static const List<Car> cars = [
    Car(
      id: 'rosso',
      brand: 'VELOCE',
      name: 'Rosso R-01',
      code: 'R-01',
      category: CarCategory.track,
      year: 2026,
      power: '720 hp',
      acceleration: '2,8 dtk',
      topSpeed: '340 km/j',
      priceMillions: 4850,
      color: Color(0xFFF04E51),
      tagline: 'Lahir untuk lintasan.',
    ),
    Car(
      id: 'aurum',
      brand: 'AURUM',
      name: 'GT S-02',
      code: 'S-02',
      category: CarCategory.grandTourer,
      year: 2025,
      power: '560 hp',
      acceleration: '3,5 dtk',
      topSpeed: '312 km/j',
      priceMillions: 3250,
      color: Color(0xFFF2B759),
      tagline: 'Elegan di setiap perjalanan.',
    ),
    Car(
      id: 'vanta',
      brand: 'VANTA',
      name: 'Eclipse E-03',
      code: 'E-03',
      category: CarCategory.electric,
      year: 2026,
      power: '880 hp',
      acceleration: '2,3 dtk',
      topSpeed: '325 km/j',
      priceMillions: 5400,
      color: Color(0xFF71A9F9),
      tagline: 'Performa generasi berikutnya.',
    ),
    Car(
      id: 'verde',
      brand: 'VERDE',
      name: 'Sprint V-04',
      code: 'V-04',
      category: CarCategory.roadster,
      year: 2025,
      power: '485 hp',
      acceleration: '3,9 dtk',
      topSpeed: '290 km/j',
      priceMillions: 2850,
      color: Color(0xFF64D7A3),
      tagline: 'Kebebasan tanpa batas.',
    ),
  ];
}
