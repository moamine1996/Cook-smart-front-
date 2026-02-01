// widgets/filter_chips.dart
import 'package:flutter/material.dart';

class FilterChips extends StatelessWidget {
  final String currentFilter;
  final Function(String) onFilterSelected;

  const FilterChips({
    Key? key,
    required this.currentFilter,
    required this.onFilterSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final filters = {
      'all': {'label': 'All', 'icon': Icons.all_inclusive},
      'expiring': {'label': 'Expiring', 'icon': Icons.warning},
      'expired': {'label': 'Expired', 'icon': Icons.error},
      'fridge': {'label': 'Fridge', 'icon': Icons.kitchen},
      'pantry': {'label': 'Pantry', 'icon': Icons.shelves},
      'freezer': {'label': 'Freezer', 'icon': Icons.ac_unit},
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: filters.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(entry.value['label']! as String, style: TextStyle(color: currentFilter == entry.key
                    ? Colors.deepOrange
                    : Colors.grey,)),
              selected: currentFilter == entry.key,
              onSelected: (selected) => onFilterSelected(entry.key),
              selectedColor: Color.fromRGBO(21, 16, 65, 1).withAlpha(40),
              checkmarkColor: Colors.transparent,
              showCheckmark: true,
              avatar: Icon(
                entry.value['icon'] as IconData,
                size: 18,
                color: currentFilter == entry.key ? Colors.deepOrange : Colors.grey,
              ),
              side: BorderSide(
                color: currentFilter == entry.key
                    ? Colors.deepOrange
                    : Colors.grey.shade400,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}