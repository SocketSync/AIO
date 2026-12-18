import 'package:finwise_app/models/category_item.dart';
import 'package:finwise_app/providers/category_provider.dart';
import 'package:finwise_app/screens/custom_categories_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CategoryItem.registerCustomCategories(const []);
  });

  group('AIO-163: Custom category management CRUD & UI', () {
    test('CategoryProvider creates, updates, deletes, validates duplicates, and persists',
        () async {
      final provider = CategoryProvider();
      await provider.loadCategories();
      expect(provider.customCategories, isEmpty);

      // Reject empty name
      expect(await provider.addCategory(name: '   ', isExpense: true),
          isNotNull);
      // Reject duplicate of built-in category (case-insensitive)
      expect(
        await provider.addCategory(name: 'food & dining', isExpense: true),
        isNotNull,
      );

      // Add custom category
      final addErr = await provider.addCategory(
        name: 'Pets & Vet',
        isExpense: true,
        iconKey: 'pets',
        color: const Color(0xFF009688),
      );
      expect(addErr, isNull);
      expect(provider.customCategories, hasLength(1));

      final created = provider.customCategories.first;
      expect(created.name, 'Pets & Vet');
      expect(created.isCustom, isTrue);
      expect(CategoryItem.getById(created.id).name, 'Pets & Vet');

      // Update custom category
      final updErr = await provider.updateCategory(
        id: created.id,
        name: 'Pet Care',
        iconKey: 'star',
      );
      expect(updErr, isNull);
      expect(provider.customCategories.first.name, 'Pet Care');
      expect(CategoryItem.getById(created.id).name, 'Pet Care');

      // Reload into a fresh provider instance from SharedPreferences
      final reloaded = CategoryProvider();
      await reloaded.loadCategories();
      expect(reloaded.customCategories, hasLength(1));
      expect(reloaded.customCategories.first.name, 'Pet Care');

      // Protect built-in category from deletion
      expect(await reloaded.deleteCategory('food_dining'), isNotNull);

      // Delete custom category
      expect(await reloaded.deleteCategory(created.id), isNull);
      expect(reloaded.customCategories, isEmpty);
    });

    testWidgets('CustomCategoriesScreen creates, edits, and deletes custom categories',
        (WidgetTester tester) async {
      final provider = CategoryProvider();
      await provider.loadCategories();
      addTearDown(provider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<CategoryProvider>.value(
          value: provider,
          child: const MaterialApp(home: CustomCategoriesScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Manage Categories'), findsOneWidget);
      expect(find.text('Custom Categories (0)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('add_custom_category_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('custom_category_name_field')), 'Gym & Fitness');
      await tester.tap(find.byKey(const Key('save_custom_category_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Custom Categories (1)'), findsOneWidget);
      expect(find.text('Gym & Fitness'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Custom Categories (0)'), findsOneWidget);
    });
  });
}
