import 'package:flutter/material.dart';

/// Named constant icon option for user-created custom categories.
/// Uses compile-time constant [IconData] values so Flutter web/release
/// icon tree-shaking never strips custom category icons.
class CustomCategoryIconOption {
  final String key;
  final String label;
  final IconData icon;

  const CustomCategoryIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });
}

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
    this.iconKey = 'category',
  });

  static const List<CustomCategoryIconOption> customIconOptions = [
    CustomCategoryIconOption(key: 'coffee', label: 'Coffee', icon: Icons.local_cafe_rounded),
    CustomCategoryIconOption(key: 'pets', label: 'Pets', icon: Icons.pets_rounded),
    CustomCategoryIconOption(key: 'flight', label: 'Travel', icon: Icons.flight_takeoff_rounded),
    CustomCategoryIconOption(key: 'gift', label: 'Gifts', icon: Icons.card_giftcard_rounded),
    CustomCategoryIconOption(key: 'school', label: 'Education', icon: Icons.school_rounded),
    CustomCategoryIconOption(key: 'fitness', label: 'Fitness', icon: Icons.fitness_center_rounded),
    CustomCategoryIconOption(key: 'home', label: 'Home', icon: Icons.home_rounded),
    CustomCategoryIconOption(key: 'devices', label: 'Tech', icon: Icons.devices_rounded),
    CustomCategoryIconOption(key: 'subscriptions', label: 'Subs', icon: Icons.subscriptions_rounded),
    CustomCategoryIconOption(key: 'spa', label: 'Self-Care', icon: Icons.spa_rounded),
    CustomCategoryIconOption(key: 'volunteer', label: 'Charity', icon: Icons.volunteer_activism_rounded),
    CustomCategoryIconOption(key: 'savings', label: 'Bonus', icon: Icons.savings_rounded),
    CustomCategoryIconOption(key: 'dividend', label: 'Dividend', icon: Icons.show_chart_rounded),
    CustomCategoryIconOption(key: 'rental', label: 'Rental', icon: Icons.apartment_rounded),
    CustomCategoryIconOption(key: 'work', label: 'Side Gig', icon: Icons.work_outline_rounded),
    CustomCategoryIconOption(key: 'tag', label: 'General', icon: Icons.label_rounded),
  ];

  /// High-contrast swatches calibrated for both Light Mode and Soft Dark Mode.
  static const List<Color> customColorOptions = [
    Color(0xFF3B82F6), // Blue
    Color(0xFF10B981), // Emerald
    Color(0xFFF59E0B), // Amber
    Color(0xFFEF4444), // Red
    Color(0xFF8B5CF6), // Violet
    Color(0xFFEC4899), // Pink
    Color(0xFF06B6D4), // Cyan
    Color(0xFFF97316), // Orange
    Color(0xFF14B8A6), // Teal
    Color(0xFF6366F1), // Indigo
  ];

  static IconData iconForKey(String key) {
    for (final opt in customIconOptions) {
      if (opt.key == key) return opt.icon;
    }
    return Icons.label_rounded;
  }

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
      name: 'Salary',
      icon: Icons.payments,
      color: Color(0xFF006C49),
      isExpense: false,
    ),
    CategoryItem(
      id: 'freelance',
      name: 'Freelance',
      icon: Icons.laptop_mac,
      color: Color(0xFF00BCD4),
      isExpense: false,
    ),
    CategoryItem(
      id: 'investments',
      name: 'Investments',
      icon: Icons.trending_up,
      color: Color(0xFF673AB7),
      isExpense: false,
    ),
    CategoryItem(
      id: 'other_income',
      name: 'Other Income',
      icon: Icons.account_balance_wallet,
      color: Color(0xFF059669),
      isExpense: false,
    ),
    CategoryItem(
      id: 'other',
      name: 'Other Expenses',
      icon: Icons.category,
      color: Color(0xFF607D8B),
      isExpense: true,
    ),
  ];

  /// Runtime registry of active user-created custom categories synchronized by
  /// `CategoryProvider` so every lookup (`getById`, charts, cards, filters)
  /// resolves from a single shared category source.
  static List<CategoryItem> _customCategories = const <CategoryItem>[];

  static List<CategoryItem> get customCategories => _customCategories;

  static void setCustomCategories(List<CategoryItem> items) {
    _customCategories = List<CategoryItem>.unmodifiable(items);
  }

  static List<CategoryItem> get allCategories => <CategoryItem>[
        ...defaultCategories,
        ..._customCategories,
      ];

  static List<CategoryItem> forType({required bool isExpense}) => allCategories
      .where((c) => c.isExpense == isExpense)
      .toList(growable: false);

  static CategoryItem getById(String id) {
    for (final c in allCategories) {
      if (c.id == id) return c;
    }
    return const CategoryItem(
      id: 'other',
      name: 'Other Expenses',
      icon: Icons.category,
      color: Color(0xFF607D8B),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'colorValue': color.toARGB32(),
        'isExpense': isExpense,
        'isCustom': true,
      };

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    final iconKey = (json['iconKey'] ?? 'tag').toString();
    final colorValue = (json['colorValue'] as num?)?.toInt() ?? 0xFF3B82F6;
    return CategoryItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString().trim(),
      icon: iconForKey(iconKey),
      color: Color(colorValue),
      isExpense: json['isExpense'] != false,
      isCustom: true,
      iconKey: iconKey,
    );
  }
}
