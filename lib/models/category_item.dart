import 'package:flutter/material.dart';

/// Describes a transaction category's label, appearance, and income/expense type.
class CategoryItem {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isExpense;
  final bool isCustom;
  final String iconKey;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isExpense = true,
    this.isCustom = false,
    this.iconKey = 'label',
  });

  /// Tree-shake-safe selectable icons for user-created custom categories (AIO-163).
  static const Map<String, IconData> selectableIcons = {
    'label': Icons.label_outline,
    'pets': Icons.pets,
    'fitness': Icons.fitness_center,
    'flight': Icons.flight_takeoff,
    'home': Icons.home_outlined,
    'coffee': Icons.coffee,
    'book': Icons.menu_book_outlined,
    'gift': Icons.card_giftcard,
    'build': Icons.build_outlined,
    'savings': Icons.savings_outlined,
    'star': Icons.star_outline,
    'work': Icons.work_outline,
  };

  /// Preset color palette for custom categories.
  static const List<Color> selectableColors = [
    Color(0xFF00236F),
    Color(0xFF006C49),
    Color(0xFFFF9800),
    Color(0xFF2196F3),
    Color(0xFF9C27B0),
    Color(0xFFE91E63),
    Color(0xFF009688),
    Color(0xFFF44336),
    Color(0xFF673AB7),
    Color(0xFF607D8B),
  ];

  static const List<CategoryItem> defaultCategories = [
    CategoryItem(
      id: 'food_dining',
      name: 'Food & Dining',
      icon: Icons.restaurant,
      color: Color(0xFFFF9800),
      isExpense: true,
    ),
    CategoryItem(
      id: 'transportation',
      name: 'Transportation',
      icon: Icons.directions_car,
      color: Color(0xFF2196F3),
      isExpense: true,
    ),
    CategoryItem(
      id: 'groceries',
      name: 'Groceries',
      icon: Icons.shopping_cart,
      color: Color(0xFF4CAF50),
      isExpense: true,
    ),
    CategoryItem(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag,
      color: Color(0xFF9C27B0),
      isExpense: true,
    ),
    CategoryItem(
      id: 'bills_utilities',
      name: 'Bills & Utilities',
      icon: Icons.receipt_long,
      color: Color(0xFFF44336),
      isExpense: true,
    ),
    CategoryItem(
      id: 'entertainment',
      name: 'Entertainment',
      icon: Icons.sports_esports,
      color: Color(0xFFE91E63),
      isExpense: true,
    ),
    CategoryItem(
      id: 'health_wellness',
      name: 'Health & Wellness',
      icon: Icons.medical_services,
      color: Color(0xFF009688),
      isExpense: true,
    ),
    CategoryItem(
      id: 'salary',
      name: 'Salary / Employment',
      icon: Icons.payments,
      color: Color(0xFF006C49),
      isExpense: false,
    ),
    CategoryItem(
      id: 'freelance',
      name: 'Freelance & Side Gig',
      icon: Icons.laptop_mac,
      color: Color(0xFF00BCD4),
      isExpense: false,
    ),
    CategoryItem(
      id: 'investments',
      name: 'Investments & Returns',
      icon: Icons.trending_up,
      color: Color(0xFF673AB7),
      isExpense: false,
    ),
    CategoryItem(
      id: 'other',
      name: 'General / Other',
      icon: Icons.category,
      color: Color(0xFF607D8B),
      isExpense: true,
    ),
  ];

  static List<CategoryItem> _customCategories = const [];

  /// Registers active custom categories so [getById] resolves them globally.
  static void registerCustomCategories(List<CategoryItem> custom) {
    _customCategories = List.unmodifiable(custom);
  }

  /// Returns all default and custom categories matching [isExpense].
  static List<CategoryItem> allForType(bool isExpense) {
    return [
      ...defaultCategories.where((c) => c.isExpense == isExpense),
      ..._customCategories.where((c) => c.isExpense == isExpense),
    ];
  }

  static CategoryItem getById(String id) {
    for (final cat in _customCategories) {
      if (cat.id == id) return cat;
    }
    return defaultCategories.firstWhere(
      (c) => c.id == id,
      orElse: () => const CategoryItem(
        id: 'other',
        name: 'General / Other',
        icon: Icons.category,
        color: Color(0xFF607D8B),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_key': iconKey,
      'color_value': color.toARGB32(),
      'is_expense': isExpense,
      'is_custom': isCustom,
    };
  }

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    final key = (json['icon_key'] ?? 'label').toString();
    final colorValue =
        (json['color_value'] as num?)?.toInt() ?? const Color(0xFF00236F).toARGB32();
    return CategoryItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Custom').toString(),
      icon: selectableIcons[key] ?? Icons.label_outline,
      color: Color(colorValue),
      isExpense: json['is_expense'] as bool? ?? true,
      isCustom: json['is_custom'] as bool? ?? true,
      iconKey: selectableIcons.containsKey(key) ? key : 'label',
    );
  }
}
