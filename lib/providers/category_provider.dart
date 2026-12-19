import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/category_item.dart';

/// State manager for user-created custom transaction categories (AIO-163).
class CategoryProvider extends ChangeNotifier {
  static const String _storageKey = 'finwise_custom_categories_flutter_v1';

  final _uuid = const Uuid();
  List<CategoryItem> _customCategories = [];
  bool _loaded = false;

  List<CategoryItem> get defaultCategories => CategoryItem.defaultCategories;
  List<CategoryItem> get customCategories => List.unmodifiable(_customCategories);
  List<CategoryItem> get allCategories =>
      [...CategoryItem.defaultCategories, ..._customCategories];
  bool get isLoaded => _loaded;

  List<CategoryItem> categoriesForType(bool isExpense) {
    return allCategories.where((c) => c.isExpense == isExpense).toList();
  }

  Future<void> loadCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _customCategories = decoded
              .whereType<Map>()
              .map((m) => CategoryItem.fromJson(Map<String, dynamic>.from(m)))
              .where((c) => c.id.isNotEmpty && c.name.trim().isNotEmpty)
              .toList();
        }
      }
    } catch (e) {
      debugPrint('[CategoryProvider] loadCategories notice: $e');
    } finally {
      _loaded = true;
      CategoryItem.registerCustomCategories(_customCategories);
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    CategoryItem.registerCustomCategories(_customCategories);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(_customCategories.map((c) => c.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('[CategoryProvider] persist notice: $e');
    }
  }

  String _sanitizeName(String raw) {
    final cleaned = raw.trim().replaceAll('<', '').replaceAll('>', '');
    return cleaned.length > 40 ? cleaned.substring(0, 40) : cleaned;
  }

  bool _isDuplicateName(String name, bool isExpense, {String? excludeId}) {
    final lower = name.toLowerCase();
    return allCategories.any(
      (c) =>
          c.isExpense == isExpense &&
          c.id != excludeId &&
          c.name.trim().toLowerCase() == lower,
    );
  }

  /// Adds a new custom category. Returns `null` on success or an error message.
  Future<String?> addCategory({
    required String name,
    required bool isExpense,
    String iconKey = 'label',
    Color color = const Color(0xFF00236F),
  }) async {
    final cleaned = _sanitizeName(name);
    if (cleaned.isEmpty) {
      return 'Category name cannot be empty.';
    }
    if (_isDuplicateName(cleaned, isExpense)) {
      return 'A category named "$cleaned" already exists.';
    }

    final safeKey =
        CategoryItem.selectableIcons.containsKey(iconKey) ? iconKey : 'label';
    final item = CategoryItem(
      id: 'custom_${_uuid.v4()}',
      name: cleaned,
      icon: CategoryItem.selectableIcons[safeKey]!,
      color: color,
      isExpense: isExpense,
      isCustom: true,
      iconKey: safeKey,
    );
    _customCategories.add(item);
    await _persist();
    notifyListeners();
    return null;
  }

  /// Updates an existing custom category. Default categories cannot be modified.
  Future<String?> updateCategory({
    required String id,
    required String name,
    String iconKey = 'label',
    Color? color,
  }) async {
    final idx = _customCategories.indexWhere((c) => c.id == id);
    if (idx == -1) {
      return 'Only custom categories can be edited.';
    }
    final existing = _customCategories[idx];
    final cleaned = _sanitizeName(name);
    if (cleaned.isEmpty) {
      return 'Category name cannot be empty.';
    }
    if (_isDuplicateName(cleaned, existing.isExpense, excludeId: id)) {
      return 'A category named "$cleaned" already exists.';
    }

    final safeKey = CategoryItem.selectableIcons.containsKey(iconKey)
        ? iconKey
        : existing.iconKey;
    _customCategories[idx] = CategoryItem(
      id: existing.id,
      name: cleaned,
      icon: CategoryItem.selectableIcons[safeKey]!,
      color: color ?? existing.color,
      isExpense: existing.isExpense,
      isCustom: true,
      iconKey: safeKey,
    );
    await _persist();
    notifyListeners();
    return null;
  }

  /// Deletes a custom category. Default categories are protected.
  Future<String?> deleteCategory(String id) async {
    final idx = _customCategories.indexWhere((c) => c.id == id);
    if (idx == -1) {
      return 'Default categories cannot be deleted.';
    }
    _customCategories.removeAt(idx);
    await _persist();
    notifyListeners();
    return null;
  }

  /// Clears custom categories from memory (e.g., on test reset).
  void resetInMemory() {
    _customCategories = [];
    CategoryItem.registerCustomCategories(const []);
    notifyListeners();
  }
}
