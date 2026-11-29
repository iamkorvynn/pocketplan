import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/pocket_plan_controller.dart';
import '../theme/app_colors.dart';
import '../utils/validators.dart';
import '../widgets/color_and_icon_picker.dart';

/// Dialog for creating a new spending category or renaming/recoloring an existing one.
class CategoryFormDialog extends StatefulWidget {
  const CategoryFormDialog({
    super.key,
    required this.controller,
    this.existing,
  });

  final PocketPlanController controller;
  final BudgetCategory? existing;

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _colorValue;
  late int _iconCodePoint;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final BudgetCategory? existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _colorValue =
        existing?.colorValue ?? AppColors.categorySwatches.first.toARGB32();
    _iconCodePoint =
        existing?.iconCodePoint ?? CategoryIcons.choices.first.codePoint;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final String name = _nameController.text.trim();
      if (_isEditing) {
        await widget.controller.updateCategory(
          widget.existing!.copyWith(
            name: name,
            colorValue: _colorValue,
            iconCodePoint: _iconCodePoint,
          ),
        );
      } else {
        await widget.controller.createCategory(
          name: name,
          colorValue: _colorValue,
          iconCodePoint: _iconCodePoint,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> existingNames = widget.controller.categories
        .map((BudgetCategory c) => c.name)
        .toList(growable: false);

    return AlertDialog(
      title: Text(_isEditing ? 'Edit Category' : 'New Category'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextFormField(
                  key: const Key('category_name_field'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Category name',
                    hintText: 'e.g., Subscriptions',
                  ),
                  validator: (String? value) => Validators.categoryName(
                    value,
                    existingNames: existingNames,
                    currentName: widget.existing?.name,
                  ),
                ),
                const SizedBox(height: 16),
                ColorAndIconPicker(
                  selectedColorValue: _colorValue,
                  selectedIconCodePoint: _iconCodePoint,
                  onColorChanged: (int v) => setState(() => _colorValue = v),
                  onIconChanged: (int v) => setState(() => _iconCodePoint = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('category_save_button'),
          onPressed: _isSaving ? null : _save,
          child: Text(_isEditing ? 'Save' : 'Create'),
        ),
      ],
    );
  }
}
