import 'package:flutter/material.dart';

const _accent = Color(0xFF4FC3F7);

class FilterChips extends StatelessWidget {
  final String selectedPlatform;
  final String selectedCategory;
  final String selectedSortBy;
  final Function(String) onPlatformChanged;
  final Function(String) onCategoryChanged;
  final Function(String) onSortByChanged;

  const FilterChips({
    super.key,
    required this.selectedPlatform,
    required this.selectedCategory,
    required this.selectedSortBy,
    required this.onPlatformChanged,
    required this.onCategoryChanged,
    required this.onSortByChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Dropdown(
            value: selectedPlatform,
            items: const {'all': 'Platform', 'pc': 'PC', 'browser': 'Browser'},
            onChanged: onPlatformChanged,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Dropdown(
            value: selectedCategory,
            items: const {
              'all': 'Kategori',
              'mmorpg': 'MMORPG',
              'shooter': 'Shooter',
              'strategy': 'Strategy',
              'moba': 'MOBA',
              'battle-royale': 'Battle Royale',
              'racing': 'Racing',
              'sports': 'Sports',
            },
            onChanged: onCategoryChanged,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Dropdown(
            value: selectedSortBy,
            items: const {
              'relevance': 'Urutkan',
              'popularity': 'Populer',
              'release-date': 'Terbaru',
              'alphabetical': 'Abjad',
            },
            onChanged: onSortByChanged,
          ),
        ),
      ],
    );
  }
}

class _Dropdown extends StatelessWidget {
  final String value;
  final Map<String, String> items;
  final Function(String) onChanged;

  const _Dropdown({required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isActive = value != 'all' && value != 'relevance';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isActive ? _accent.withOpacity(0.1) : Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isActive ? _accent.withOpacity(0.5) : Colors.white12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A2E3B),
          iconEnabledColor: isActive ? _accent : Colors.white38,
          iconSize: 18,
          items: items.entries.map((e) => DropdownMenuItem(
            value: e.key,
            child: Text(e.value, style: TextStyle(color: e.key == value ? _accent : Colors.white, fontSize: 12)),
          )).toList(),
          onChanged: (v) { if (v != null) onChanged(v); },
          selectedItemBuilder: (_) => items.entries.map((e) => Align(
            alignment: Alignment.centerLeft,
            child: Text(e.value, style: TextStyle(color: isActive ? _accent : Colors.white54, fontSize: 12, fontWeight: isActive ? FontWeight.w700 : FontWeight.normal), overflow: TextOverflow.ellipsis),
          )).toList(),
        ),
      ),
    );
  }
}
