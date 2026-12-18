import 'package:flutter/material.dart';
import '../models/category_item.dart';
import '../theme/app_theme.dart';

/// Reusable searchable category chip selector (AIO-162).
///
/// Filters [categories] case-insensitively by name or ID and provides an
/// inline empty-match state with a one-tap clear action.
class SearchableCategorySelector extends StatefulWidget {
  final List<CategoryItem> categories;
  final String selectedCategoryId;
  final ValueChanged<String> onSelected;
  final bool compact;

  const SearchableCategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
    this.compact = false,
  });

  @override
  State<SearchableCategorySelector> createState() =>
      _SearchableCategorySelectorState();
}

class _SearchableCategorySelectorState
    extends State<SearchableCategorySelector> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CategoryItem> get _filteredCategories {
    final trimmed = _query.trim().toLowerCase();
    if (trimmed.isEmpty) return widget.categories;
    return widget.categories.where((cat) {
      return cat.name.toLowerCase().contains(trimmed) ||
          cat.id.toLowerCase().contains(trimmed);
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredCategories;
    final horizontalPad = widget.compact ? 10.0 : 12.0;
    final verticalPad = widget.compact ? 6.0 : 8.0;
    final iconSize = widget.compact ? 14.0 : 16.0;
    final fontSize = widget.compact ? 11.0 : 12.0;
    final chipRadius = widget.compact ? 20.0 : 24.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
            border: Border.all(color: AppColors.borderNeutral),
          ),
          child: TextField(
            key: const Key('category_search_field'),
            controller: _searchController,
            onChanged: (val) => setState(() => _query = val),
            style: TextStyle(fontSize: widget.compact ? 12 : 13),
            decoration: InputDecoration(
              hintText: 'Search categories...',
              prefixIcon: Icon(
                Icons.search,
                size: widget.compact ? 18 : 20,
                color: AppColors.textMuted,
              ),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear category search',
                      icon: Icon(
                        Icons.clear,
                        size: widget.compact ? 16 : 18,
                        color: AppColors.textMuted,
                      ),
                      onPressed: _clearSearch,
                    )
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: widget.compact ? 9 : 11,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderNeutral),
            ),
            child: Row(
              children: [
                const Icon(Icons.search_off,
                    size: 18, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No matching categories for "${_query.trim()}"',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _clearSearch,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Clear search'),
                ),
              ],
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filtered.map((cat) {
              final isSelected = cat.id == widget.selectedCategoryId;
              return Semantics(
                button: true,
                selected: isSelected,
                label:
                    '${cat.name} category${isSelected ? ', selected' : ''}',
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => widget.onSelected(cat.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPad,
                      vertical: verticalPad,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? cat.color.withValues(alpha: 0.16)
                          : AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(chipRadius),
                      border: Border.all(
                        color:
                            isSelected ? cat.color : AppColors.borderNeutral,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cat.icon,
                          size: iconSize,
                          color: isSelected ? cat.color : AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : (widget.compact
                                    ? FontWeight.normal
                                    : FontWeight.w500),
                            color: isSelected
                                ? cat.color
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}
