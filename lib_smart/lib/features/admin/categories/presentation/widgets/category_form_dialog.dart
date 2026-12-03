import 'package:flutter/material.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/shared/data/models/admin_category_model.dart';

class AdminCategoryFormData {
  const AdminCategoryFormData({
    required this.name,
    required this.description,
  });

  final String name;
  final String description;
}

class CategoryFormDialog extends StatefulWidget {
  const CategoryFormDialog({this.category, super.key});

  final AdminCategoryModel? category;

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.category?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.pop(
      context,
      AdminCategoryFormData(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'Tambah Kategori' : 'Edit Kategori'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama kategori'),
                maxLength: 100,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama kategori wajib diisi.'
                    : null,
              ),
              const SizedBox(height: AppTheme.spacingSmall),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
