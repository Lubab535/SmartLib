import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/books/presentation/widgets/book_cover_picker.dart';
import 'package:lib_smart/features/admin/shared/data/models/admin_category_model.dart';
import 'package:lib_smart/shared/widgets/app_button.dart';

class AdminBookEditorFields extends StatelessWidget {
  const AdminBookEditorFields({
    required this.formKey,
    required this.categories,
    required this.categoryId,
    required this.onCategoryChanged,
    required this.titleController,
    required this.authorController,
    required this.publisherController,
    required this.yearController,
    required this.isbnController,
    required this.stockController,
    required this.onPickCover,
    required this.selectedCover,
    required this.existingCoverUrl,
    required this.isSaving,
    required this.onSave,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final List<AdminCategoryModel> categories;
  final int? categoryId;
  final ValueChanged<int?> onCategoryChanged;
  final TextEditingController titleController;
  final TextEditingController authorController;
  final TextEditingController publisherController;
  final TextEditingController yearController;
  final TextEditingController isbnController;
  final TextEditingController stockController;
  final VoidCallback onPickCover;
  final XFile? selectedCover;
  final String? existingCoverUrl;
  final bool isSaving;
  final VoidCallback onSave;

  String? _required(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Bagian ini wajib diisi.'
        : null;
  }

  String? _integer(String? value, {required int min, required int max}) {
    final number = int.tryParse(value ?? '');
    if (number == null || number < min || number > max) {
      return 'Masukkan angka antara $min dan $max.';
    }
    return null;
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    required int maxLength,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      maxLength: maxLength,
      validator: _required,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryExists = categories.any(
      (category) => category.id == categoryId,
    );
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        children: [
          DropdownButtonFormField<int>(
            initialValue: categoryExists ? categoryId : null,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: categories
                .map(
                  (category) => DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
                )
                .toList(),
            validator: (value) => value == null ? 'Pilih kategori buku.' : null,
            onChanged: onCategoryChanged,
          ),
          const SizedBox(height: AppTheme.spacingMedium),
          _textField(titleController, 'Judul buku', maxLength: 200),
          _textField(authorController, 'Penulis', maxLength: 100),
          _textField(publisherController, 'Penerbit', maxLength: 100),
          TextFormField(
            controller: yearController,
            decoration: const InputDecoration(labelText: 'Tahun terbit'),
            keyboardType: TextInputType.number,
            validator: (value) => _integer(value, min: 1901, max: 2155),
          ),
          TextFormField(
            controller: isbnController,
            decoration: const InputDecoration(labelText: 'ISBN'),
            maxLength: 20,
            validator: _required,
          ),
          TextFormField(
            controller: stockController,
            decoration: const InputDecoration(labelText: 'Stok'),
            keyboardType: TextInputType.number,
            validator: (value) => _integer(
              value,
              min: 0,
              max: 2147483647,
            ),
          ),
          const SizedBox(height: AppTheme.spacingMedium),
          BookCoverPicker(
            onPick: onPickCover,
            selectedImage: selectedCover,
            existingCoverUrl: existingCoverUrl,
          ),
          const SizedBox(height: AppTheme.spacingLarge),
          AppButton(
            label: 'Simpan Buku',
            isLoading: isSaving,
            onPressed: onSave,
          ),
        ],
      ),
    );
  }
}
