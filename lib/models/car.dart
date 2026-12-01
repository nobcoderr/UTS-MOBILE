import 'package:flutter/material.dart';

enum CarCategory {
  track('Track'),
  grandTourer('Grand Tourer'),
  electric('Electric'),
  roadster('Roadster');

  const CarCategory(this.label);
  final String label;
}

/// Immutable, fictional showcase data; not a live vehicle listing.
@immutable
class Car {
  const Car({
    required this.id,
    required this.brand,
    required this.name,
    required this.code,
    required this.category,
    required this.year,
    required this.power,
    required this.acceleration,
    required this.topSpeed,
    required this.priceMillions,
    required this.color,
    required this.tagline,
  });

  static const int frameCount = 24;
  final String id;
  final String brand;
  final String name;
  final String code;
  final CarCategory category;
  final int year;
  final String power;
  final String acceleration;
  final String topSpeed;
  final int priceMillions;
  final Color color;
  final String tagline;

  String get displayName => '$brand $name';
  String get priceLabel {
    if (priceMillions >= 1000) {
      return 'Rp ${(priceMillions / 1000).toStringAsFixed(2).replaceAll('.', ',')} M';
    }
    return 'Rp $priceMillions jt';
  }

  /// One view every 15 degrees, generated offline from the actual 3D mesh.
  String frameAsset(int frame) =>
      'assets/cars/$id/${(frame % frameCount).toString().padLeft(2, '0')}.webp';
}
