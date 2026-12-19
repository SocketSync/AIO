import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../providers/category_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_page_container.dart';

/// Custom Category Management screen allowing users to add, edit, and delete
/// personalized Expense & Income categories alongside built-in defaults (AIO-163).
class CustomCategoriesScreen extends StatefulWidget {
  const CustomCategoriesScreen({super.key});

  @override
  State<CustomCategoriesScreen> createState() => _CustomCategoriesScreenState();
}

class _CustomCategoriesScreenState extends State<CustomCategoriesScreen> {
  bool _showExpense = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<CategoryProvider>();
      if (!provider.isLoaded) {
        provider.loadCategories();
      }
    });
  }

  Future<void> _openCategoryDialog(
    BuildContext context,
    CategoryProvider provider, {
    CategoryItem? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _CategoryEditorDialog(
        provider: provider,
        initialIsExpense: existing?.isExpense ?? _showExpense,
        existing: existing,
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CategoryProvider provider,
    CategoryItem category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Custom Category'),
        content: Text('Delete "${category.name}"? Existing transactions keep their category ID.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.deleteCategory(category.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Manage Categories',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      floatingActionButton: Consumer<CategoryProvider>(
        builder: (context, provider, _) => FloatingActionButton.extended(
          key: const Key('add_custom_category_fab'),
          onPressed: () => _openCategoryDialog(context, provider),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Add Category'),
        ),
      ),
      body: SafeArea(
        child: Consumer<CategoryProvider>(
          builder: (context, provider, _) {
            final customList = provider.customCategories
                .where((c) => c.isExpense == _showExpense)
                .toList();
            final defaultList = provider.defaultCategories
                .where((c) => c.isExpense == _showExpense)
                .toList();

            return ResponsivePageContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Expense')),
                      ButtonSegment(value: false, label: Text('Income')),
                    ],
                    selected: {_showExpense},
                    onSelectionChanged: (vals) =>
                        setState(() => _showExpense = vals.first),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Custom Categories (${customList.length})',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (customList.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: AppTheme.cardDecoration(),
                      child: const Text(
                        'No custom categories yet. Tap "Add Category" to create one.',
                        style:
                            TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    )
                  else
                    ...customList.map(
                      (cat) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: cat.color.withValues(alpha: 0.14),
                            child: Icon(cat.icon, color: cat.color, size: 20),
                          ),
                          title: Text(
                            cat.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: const Text(
                            'Custom category',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textMuted),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit category',
                                icon: const Icon(Icons.edit_outlined,
                                    size: 19, color: AppColors.primary),
                                onPressed: () => _openCategoryDialog(
                                  context,
                                  provider,
                                  existing: cat,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete category',
                                icon: const Icon(Icons.delete_outline,
                                    size: 19, color: AppColors.error),
                                onPressed: () =>
                                    _confirmDelete(context, provider, cat),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Built-in Categories (${defaultList.length})',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...defaultList.map(
                    (cat) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: cat.color.withValues(alpha: 0.14),
                          child: Icon(cat.icon, color: cat.color, size: 20),
                        ),
                        title: Text(
                          cat.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: const Chip(
                          label: Text('Built-in', style: TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 72),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryEditorDialog extends StatefulWidget {
  final CategoryProvider provider;
  final bool initialIsExpense;
  final CategoryItem? existing;

  const _CategoryEditorDialog({
    required this.provider,
    required this.initialIsExpense,
    this.existing,
  });

  @override
  State<_CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<_CategoryEditorDialog> {
  late final TextEditingController _nameController;
  late String _selectedIconKey;
  late Color _selectedColor;
  late bool _isExpense;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedIconKey = widget.existing?.iconKey ?? 'label';
    _selectedColor =
        widget.existing?.color ?? CategoryItem.selectableColors.first;
    _isExpense = widget.existing?.isExpense ?? widget.initialIsExpense;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return AlertDialog(
      title: Text(existing == null ? 'New Custom Category' : 'Edit Category'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (existing == null) ...[
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Expense')),
                  ButtonSegment(value: false, label: Text('Income')),
                ],
                selected: {_isExpense},
                onSelectionChanged: (vals) {
                  setState(() => _isExpense = vals.first);
                },
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const Key('custom_category_name_field'),
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Category Name',
                hintText: 'e.g. Pets, Subscriptions, Bonus',
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Icon',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CategoryItem.selectableIcons.entries.map((entry) {
                final active = entry.key == _selectedIconKey;
                return InkWell(
                  onTap: () => setState(() => _selectedIconKey = entry.key),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: active
                          ? _selectedColor.withValues(alpha: 0.16)
                          : AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active
                            ? _selectedColor
                            : AppColors.borderNeutral,
                        width: active ? 1.5 : 1,
                      ),
                    ),
                    child: Icon(
                      entry.value,
                      size: 20,
                      color: active ? _selectedColor : AppColors.textMuted,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text(
              'Color',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CategoryItem.selectableColors.map((c) {
                final active = c.toARGB32() == _selectedColor.toARGB32();
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = c),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? Colors.black87 : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: active
                        ? const Icon(Icons.check, size: 15, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save_custom_category_btn'),
          onPressed: () async {
            final navigator = Navigator.of(context);
            final err = existing == null
                ? await widget.provider.addCategory(
                    name: _nameController.text,
                    isExpense: _isExpense,
                    iconKey: _selectedIconKey,
                    color: _selectedColor,
                  )
                : await widget.provider.updateCategory(
                    id: existing.id,
                    name: _nameController.text,
                    iconKey: _selectedIconKey,
                    color: _selectedColor,
                  );
            if (!mounted) return;
            if (err != null) {
              setState(() => _errorText = err);
              return;
            }
            navigator.pop();
          },
          child: Text(existing == null ? 'Add Category' : 'Save'),
        ),
      ],
    );
  }
}
