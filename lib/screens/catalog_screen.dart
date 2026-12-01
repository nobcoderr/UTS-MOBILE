import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/catalog_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/car_tile.dart';
import '../widgets/catalog_filters.dart';
import '../widgets/hero_card.dart';

/// One screen. Filtering, selection, and favorites update this same screen.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  final _collectionKey = GlobalKey();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<CatalogController>().setQuery('');
  }

  void _reset() {
    _searchController.clear();
    context.read<CatalogController>().resetFilters();
  }

  void _showFavorites() {
    final state = context.read<CatalogController>();
    state.toggleFavoritesOnly();
    FocusManager.instance.primaryFocus?.unfocus();
    final collectionContext = _collectionKey.currentContext;
    if (state.favoritesOnly && collectionContext != null) {
      Scrollable.ensureVisible(collectionContext,
        duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    }
  }

  void _selectCar(String id) {
    context.read<CatalogController>().selectCar(id);
    FocusManager.instance.primaryFocus?.unfocus();
    if (_scrollController.hasClients) {
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogController>();
    final cars = state.visibleCars;
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            // Single vertical scroll surface; no BottomNavigationBar or extra route.
            child: ListView(
              key: const ValueKey('catalog-scroll'),
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(19, 12, 19, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                Row(
                  children: [
                    const Expanded(child: BrandMark()),
                    const SizedBox(width: 8),
                    _FavoritesToggle(
                      active: state.favoritesOnly,
                      count: state.favoriteCount,
                      onPressed: _showFavorites,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Container(width: 18, height: 2,
                      decoration: BoxDecoration(color: VeloceTheme.primary,
                        borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 7),
                    const Expanded(child: Text('THE PERFORMANCE COLLECTION',
                      style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700,
                        letterSpacing: 1.55, color: VeloceTheme.muted))),
                  ],
                ),
                const SizedBox(height: 7),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.headlineLarge,
                    children: const [
                      TextSpan(text: 'Drive beyond'),
                      TextSpan(text: '.', style: TextStyle(color: VeloceTheme.primary)),
                    ],
                  ),
                  textScaler: MediaQuery.textScalerOf(context),
                ),
                const SizedBox(height: 5),
                const Text('Eksplorasi koleksi mobil sport dalam 360°.',
                  style: TextStyle(fontSize: 12, color: VeloceTheme.muted, height: 1.35)),
                const SizedBox(height: 15),
                const HeroCard(),
                const SizedBox(height: 22),
                Row(
                  key: _collectionKey,
                  children: [
                    Expanded(child: Text(state.favoritesOnly ? 'Koleksi favorit' : 'Jelajahi koleksi',
                      style: Theme.of(context).textTheme.titleLarge)),
                    const SizedBox(width: 7),
                    Text('${cars.length} mobil', key: const ValueKey('result-count'),
                      style: const TextStyle(fontSize: 12, color: VeloceTheme.muted, fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 11),
                CatalogFilters(searchController: _searchController, onClearSearch: _clearSearch),
                if (state.favoritesOnly) ...[
                  const SizedBox(height: 2),
                  Row(children: [
                    const Icon(Icons.favorite_rounded, size: 14, color: VeloceTheme.primary),
                    const SizedBox(width: 6),
                    const Expanded(child: Text('Hanya menampilkan favorit',
                      style: TextStyle(fontSize: 11, color: VeloceTheme.muted))),
                    TextButton(onPressed: _showFavorites, child: const Text('Tampilkan semua')),
                  ]),
                ],
                const SizedBox(height: 6),
                if (cars.isEmpty)
                  _EmptyResults(favoritesOnly: state.favoritesOnly, onReset: _reset)
                else
                  for (final car in cars) ...[
                    CarTile(
                      key: ValueKey('tile-${car.id}'),
                      car: car,
                      selected: state.selected.id == car.id,
                      favorite: state.isFavorite(car.id),
                      onSelect: () => _selectCar(car.id),
                      onFavorite: () => state.toggleFavorite(car.id),
                    ),
                    const SizedBox(height: 9),
                  ],
                const SizedBox(height: 11),
                const Divider(color: VeloceTheme.line),
                const SizedBox(height: 5),
                const Text('VELOCE  /  STUDENT CONCEPT 2026', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: VeloceTheme.muted, letterSpacing: 1.15,
                    fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                const Text('Empat varian warna konsep dari satu model.\nNama, kategori, harga, dan spesifikasi: data dummy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, height: 1.4, color: VeloceTheme.muted)),
                const SizedBox(height: 8),
                const Text('Model: Ferrari 458 Italia by vicent091036\nCC BY 4.0 • Material dan render dimodifikasi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10.5, height: 1.4, color: VeloceTheme.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoritesToggle extends StatelessWidget {
  const _FavoritesToggle({required this.active, required this.count, required this.onPressed});
  final bool active;
  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      button: true,
      label: active ? 'Tampilkan seluruh koleksi' : 'Lihat $count mobil favorit',
      child: IconButton(
        key: const ValueKey('favorites-filter'),
        tooltip: active ? 'Tampilkan semua mobil' : 'Tampilkan mobil favorit',
        onPressed: onPressed,
        isSelected: active,
        style: IconButton.styleFrom(
          backgroundColor: active ? const Color(0xFF4D2328) : VeloceTheme.surface,
          side: BorderSide(color: active ? VeloceTheme.primary : VeloceTheme.line),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.all(10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: active ? VeloceTheme.primary : VeloceTheme.text, size: 23),
            if (count > 0)
              Positioned(top: -6, right: -7, child: Container(
                width: 17, height: 17, alignment: Alignment.center,
                decoration: BoxDecoration(color: VeloceTheme.primary,
                  shape: BoxShape.circle, border: Border.all(color: VeloceTheme.background)),
                child: Text('$count', style: const TextStyle(fontSize: 10,
                  fontWeight: FontWeight.w800, color: Colors.white)),
              )),
          ],
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.favoritesOnly, required this.onReset});
  final bool favoritesOnly;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('empty-results'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: VeloceTheme.surface,
        borderRadius: BorderRadius.circular(16), border: Border.all(color: VeloceTheme.line)),
      child: Column(children: [
        Icon(favoritesOnly ? Icons.favorite_border_rounded : Icons.search_off_rounded,
          color: VeloceTheme.muted, size: 35),
        const SizedBox(height: 10),
        Text(favoritesOnly ? 'Tidak ada favorit yang cocok' : 'Mobil tidak ditemukan',
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 16,
            color: VeloceTheme.text, fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        const Text('Ubah pencarian atau filter untuk melihat koleksi lainnya.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: VeloceTheme.muted)),
        const SizedBox(height: 12),
        OutlinedButton.icon(key: const ValueKey('reset-filters'), onPressed: onReset,
          icon: const Icon(Icons.refresh_rounded, size: 18), label: const Text('Atur ulang filter')),
      ]),
    );
  }
}
