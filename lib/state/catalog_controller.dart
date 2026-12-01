import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/car.dart';

/// Single source of truth for catalog selection and filtering.
/// This has no dependencies on widgets, HTTP, storage, or navigation.
class CatalogController extends ChangeNotifier {
  CatalogController(List<Car> cars)
      : assert(cars.isNotEmpty),
        _cars = List<Car>.unmodifiable(cars),
        _selected = cars.first;

  final List<Car> _cars;
  Car _selected;
  String _query = '';
  CarCategory? _category;
  bool _favoritesOnly = false;
  final Set<String> _favoriteIds = <String>{};

  List<Car> get cars => _cars;
  Car get selected => _selected;
  String get query => _query;
  CarCategory? get category => _category;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _favoriteIds.length;
  Set<String> get favoriteIds => UnmodifiableSetView(_favoriteIds);
  bool isFavorite(String id) => _favoriteIds.contains(id);
  bool get hasFilters =>
      _query.trim().isNotEmpty || _category != null || _favoritesOnly;
  int get selectedIndex => _cars.indexOf(_selected);

  List<Car> get visibleCars {
    final terms = _query.trim().toLowerCase().split(RegExp(r'\s+'));
    return _cars.where((car) {
      final searchable =
          '${car.brand} ${car.name} ${car.code} ${car.category.label} ${car.year}'
              .toLowerCase();
      return (_category == null || car.category == _category) &&
          (!_favoritesOnly || isFavorite(car.id)) &&
          terms.every((term) => searchable.contains(term));
    }).toList(growable: false);
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(CarCategory? category) {
    if (_category == category) return;
    _category = category;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (!_cars.any((car) => car.id == id)) return;
    if (!_favoriteIds.remove(id)) _favoriteIds.add(id);
    notifyListeners();
  }

  void selectCar(String id) {
    if (_selected.id == id) return;
    final index = _cars.indexWhere((car) => car.id == id);
    if (index == -1) return;
    _selected = _cars[index];
    notifyListeners();
  }

  void resetFilters() {
    if (!hasFilters && _query.isEmpty) return;
    _query = '';
    _category = null;
    _favoritesOnly = false;
    notifyListeners();
  }
}
