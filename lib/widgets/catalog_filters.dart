import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/car.dart';
import '../state/catalog_controller.dart';
import '../theme/app_theme.dart';

class CatalogFilters extends StatelessWidget {
  const CatalogFilters({super.key, required this.searchController, required this.onClearSearch});
  final TextEditingController searchController;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CatalogController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const ValueKey('catalog-search'),
          controller: searchController,
          onChanged: state.setQuery,
          textInputAction: TextInputAction.search,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          style: const TextStyle(fontSize: 14, color: VeloceTheme.text),
          decoration: InputDecoration(
            hintText: 'Cari mobil, merek, atau kategori',
            hintStyle: const TextStyle(fontSize: 13, color: VeloceTheme.muted),
            prefixIcon: const Icon(Icons.search_rounded, size: 22, color: VeloceTheme.muted),
            suffixIcon: state.query.isNotEmpty
                ? IconButton(
                    key: const ValueKey('clear-search'),
                    tooltip: 'Hapus pencarian',
                    icon: const Icon(Icons.close_rounded, size: 19),
                    onPressed: onClearSearch,
                  ) : null,
            filled: true,
            fillColor: VeloceTheme.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: VeloceTheme.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: VeloceTheme.primary, width: 1.4),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Horizontal ListView is constrained by an explicit height.
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(17) + 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: CarCategory.values.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 7),
            itemBuilder: (context, index) {
              final category = index == 0 ? null : CarCategory.values[index - 1];
              final selected = state.category == category;
              return Center(
                child: ChoiceChip(
                  key: ValueKey('filter-${category?.name ?? 'all'}'),
                  label: Text(category?.label ?? 'Semua'),
                  selected: selected,
                  onSelected: (_) => state.setCategory(category),
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? VeloceTheme.text : VeloceTheme.muted,
                  ),
                  backgroundColor: VeloceTheme.surface,
                  selectedColor: const Color(0xFF56282E),
                  side: BorderSide(color: selected ? const Color(0xFF9D444A) : VeloceTheme.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
