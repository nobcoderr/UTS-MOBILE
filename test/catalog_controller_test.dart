import 'package:flutter_test/flutter_test.dart';
import 'package:veloce/data/car_catalog.dart';
import 'package:veloce/models/car.dart';
import 'package:veloce/state/catalog_controller.dart';

void main() {
  late CatalogController state;
  setUp(() => state = CatalogController(CarCatalog.cars));
  tearDown(() => state.dispose());

  test('initial selection and all four dummy cars', () {
    expect(state.selected.id, 'rosso');
    expect(state.selectedIndex, 0);
    expect(state.visibleCars.length, 4);
    expect(state.favoriteCount, 0);
    expect(state.hasFilters, false);
  });
  test('search ignores case, whitespace, and matches multiple terms', () {
    state.setQuery('  vAnTa  electric  ');
    expect(state.visibleCars.map((c) => c.id), ['vanta']);
    state.setQuery('unmatched vehicle');
    expect(state.visibleCars, isEmpty);
    state.setQuery('2025');
    expect(state.visibleCars.map((c) => c.id), ['aurum','verde']);
  });
  test('category and query compose without changing the hero', () {
    state.setCategory(CarCategory.electric);
    expect(state.visibleCars.single.id, 'vanta');
    state.setQuery('rosso');
    expect(state.visibleCars, isEmpty);
    expect(state.selected.id, 'rosso');
    state.resetFilters();
    expect(state.visibleCars.length, 4);
  });
  test('favorites add/remove, filter, reset and unknown IDs', () {
    state.toggleFavorite('aurum');
    state.toggleFavorite('verde');
    state.toggleFavorite('unknown');
    expect(state.favoriteCount, 2);
    state.toggleFavoritesOnly();
    expect(state.visibleCars.map((c) => c.id), ['aurum','verde']);
    state.setCategory(CarCategory.roadster);
    expect(state.visibleCars.single.id, 'verde');
    state.toggleFavorite('verde');
    expect(state.visibleCars, isEmpty);
    state.resetFilters();
    expect(state.visibleCars.length, 4);
    expect(state.isFavorite('aurum'), true);
  });
  test('select a known car and ignore unknown id', () {
    state.selectCar('vanta');
    expect(state.selected.name, 'Eclipse E-03');
    expect(state.selectedIndex, 2);
    state.selectCar('not-a-car');
    expect(state.selected.id, 'vanta');
  });
  test('ChangeNotifier emits exactly once on each real change', () {
    var count = 0;
    state.addListener(() => count++);
    state.setQuery('Aurum');
    state.setQuery('Aurum');
    state.setCategory(CarCategory.grandTourer);
    state.setCategory(CarCategory.grandTourer);
    state.selectCar('aurum');
    state.selectCar('aurum');
    state.toggleFavorite('aurum');
    state.resetFilters();
    expect(count, 5);
  });
  test('rotation wraps into 24 assets and pricing is formatted', () {
    final car = CarCatalog.cars.first;
    expect(car.frameAsset(0), 'assets/cars/rosso/00.webp');
    expect(car.frameAsset(24), car.frameAsset(0));
    expect(car.frameAsset(-1), 'assets/cars/rosso/23.webp');
    expect(car.priceLabel, 'Rp 4,85 M');
  });
}
