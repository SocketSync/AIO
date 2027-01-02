import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category_item.dart';
import 'transaction_provider.dart';

/// Single shared state provider for built-in + user-created custom categories
/// (both Expense and Income), persisted per user / demo mode in localStorage
/// (`SharedPreferences`).
class CategoryProvider extends ChangeNotifier {
  static const String _storagePrefix = 'finwise_custom_categories_v1_';

  String _activeUserId = 'guest';
  List<CategoryItem> _customCategories = <CategoryItem>[];

  List<CategoryItem> get customCategories =>
      List<CategoryItem>.unmodifiable(_customCategories);

  List<CategoryItem> get allCategories => CategoryItem.allCategories;

  List<CategoryItem> forType({required bool isExpense}) =>
      CategoryItem.forType(isExpense: isExpense);

  String _storageKey(String userId) {
    final clean = userId.trim().isEmpty ? 'guest' : userId.trim();
    return '$_storagePrefix$clean';
  }

  /// Loads custom categories scoped to [userId] (including demo accounts).
  Future<void> loadForUser(String userId) async {
    _activeUserId = userId.trim().isEmpty ? 'guest' : userId.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey(_activeUserId));
      if (raw != null && raw.trim().isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _customCategories = decoded
              .whereType<Map>()
              .map((e) => CategoryItem.fromJson(Map<String, dynamic>.from(e)))
              .where((c) => c.id.isNotEmpty && c.name.isNotEmpty)
              .toList();
        } else {
          _customCategories = <CategoryItem>[];
        }
      } else {
        _customCategories = <CategoryItem>[];
      }
    } catch (_) {
      _customCategories = <CategoryItem>[];
    }
    CategoryItem.setCustomCategories(_customCategories);
    notifyListeners();
  }

  /// Resets in-memory custom categories on sign-out without deleting stored
  /// preferences for other users.
  void clear() {
    _activeUserId = 'guest';
    _customCategories = <CategoryItem>[];
    CategoryItem.setCustomCategories(const <CategoryItem>[]);
    notifyListeners();
  }

  /// Validates a candidate category name against existing built-in and custom
  /// categories of the same type (`isExpense`), returning an error message or
  /// `null` if valid.
  String? validateCategoryName(String rawName, {required bool isExpense}) {
    final name = rawName.trim();
    if (name.isEmpty) return 'Please enter a category name';
    if (name.length > 28) return 'Keep category name under 28 characters';
    final normalized = name.toLowerCase();
    final exists = CategoryItem.forType(isExpense: isExpense)
        .any((c) => c.name.trim().toLowerCase() == normalized);
    if (exists) {
      return 'A ${isExpense ? "expense" : "income"} category named "$name" already exists';
    }
    return null;
  }

  /// Creates and persists a new custom category and merges it immediately into
  /// the shared [CategoryItem] registry.
  Future<CategoryItem> addCustomCategory({
    required String name,
    required String iconKey,
    required Color color,
    required bool isExpense,
  }) async {
    final validationError = validateCategoryName(name, isExpense: isExpense);
    if (validationError != null) {
      throw ArgumentError(validationError);
    }

    final trimmed = name.trim();
    final slug = trimmed
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final id =
        'custom_${isExpense ? "exp" : "inc"}_${slug.isEmpty ? "cat" : slug}_${DateTime.now().millisecondsSinceEpoch}';

    final created = CategoryItem(
      id: id,
      name: trimmed,
      icon: CategoryItem.iconForKey(iconKey),
      color: color,
      isExpense: isExpense,
      isCustom: true,
      iconKey: iconKey,
    );

    _customCategories = <CategoryItem>[..._customCategories, created];
    CategoryItem.setCustomCategories(_customCategories);
    notifyListeners();
    await _persist();
    return created;
  }

  /// Deletes a user-created custom category (built-in categories cannot be
  /// deleted) and safely reassigns any affected transactions in [txProvider]
  /// to `Other Expenses` (`other`) or `Other Income` (`other_income`).
  Future<bool> deleteCustomCategory(
    String id, {
    TransactionProvider? txProvider,
  }) async {
    final index = _customCategories.indexWhere((c) => c.id == id);
    if (index == -1) return false;

    final removed = _customCategories[index];
    if (!removed.isCustom) return false;

    final fallbackId = removed.isExpense ? 'other' : 'other_income';
    _customCategories = List<CategoryItem>.from(_customCategories)
      ..removeAt(index);
    CategoryItem.setCustomCategories(_customCategories);
    notifyListeners();
    await _persist();

    if (txProvider != null) {
      await txProvider.reassignCategory(id, fallbackId);
    }
    return true;
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded =
          jsonEncode(_customCategories.map((c) => c.toJson()).toList());
      await prefs.setString(_storageKey(_activeUserId), encoded);
    } catch (_) {}
  }
}
