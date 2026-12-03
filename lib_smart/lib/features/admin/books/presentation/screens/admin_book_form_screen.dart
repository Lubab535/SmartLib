import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/features/admin/books/data/models/admin_book_model.dart';
import 'package:lib_smart/features/admin/books/presentation/widgets/admin_book_editor_fields.dart';
import 'package:lib_smart/features/admin/books/providers/admin_books_provider.dart';
import 'package:lib_smart/features/admin/categories/providers/admin_categories_provider.dart';
import 'package:lib_smart/features/admin/shared/data/models/admin_category_model.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';

class AdminBookFormScreen extends ConsumerStatefulWidget {
  const AdminBookFormScreen({this.book, super.key});

  final AdminBookModel? book;

  @override
  ConsumerState<AdminBookFormScreen> createState() =>
      _AdminBookFormScreenState();
}

class _AdminBookFormScreenState extends ConsumerState<AdminBookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _publisherController;
  late final TextEditingController _yearController;
  late final TextEditingController _isbnController;
  late final TextEditingController _stockController;
  final _picker = ImagePicker();
  int? _categoryId;
  XFile? _cover;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final book = widget.book;
    _titleController = TextEditingController(text: book?.title ?? '');
    _authorController = TextEditingController(text: book?.author ?? '');
    _publisherController = TextEditingController(text: book?.publisher ?? '');
    _yearController = TextEditingController(
      text: book?.publishYear.toString() ?? '',
    );
    _isbnController = TextEditingController(text: book?.isbn ?? '');
    _stockController = TextEditingController(text: book?.stock.toString() ?? '');
    _categoryId = book?.categoryId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _publisherController.dispose();
    _yearController.dispose();
    _isbnController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() => _cover = image);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sampul tidak dapat dipilih. Coba lagi.')),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) {
      return;
    }
    setState(() => _isSaving = true);
    final fields = {
      'category_id': _categoryId,
      'title': _titleController.text.trim(),
      'author': _authorController.text.trim(),
      'publisher': _publisherController.text.trim(),
      'publish_year': int.parse(_yearController.text),
      'isbn': _isbnController.text.trim(),
      'stock': int.parse(_stockController.text),
    };

    try {
      final notifier = ref.read(adminBooksProvider.notifier);
      if (widget.book == null) {
        await notifier.create(fields: fields, coverPath: _cover?.path);
      } else {
        await notifier.updateBook(
          id: widget.book!.id,
          fields: fields,
          coverPath: _cover?.path,
        );
      }
      if (mounted) {
        context.pop();
      }
    } catch (error) {
      if (mounted) {
        final message = error is ApiException
            ? error.message
            : 'Buku belum dapat disimpan.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(adminCategoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? 'Tambah Buku' : 'Edit Buku'),
      ),
      body: categories.when(
        loading: () => const LoadingView(message: 'Memuat kategori...'),
        error: (error, stackTrace) => ErrorView(
          message: error is ApiException
              ? error.message
              : 'Kategori belum dapat dimuat.',
          onRetry: () => ref.invalidate(adminCategoriesProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const ErrorView(
              message: 'Buat kategori terlebih dahulu sebelum menambah buku.',
            );
          }
          return _buildForm(items);
        },
      ),
    );
  }

  Widget _buildForm(List<AdminCategoryModel> categories) {
    return AdminBookEditorFields(
      formKey: _formKey,
      categories: categories,
      categoryId: _categoryId,
      onCategoryChanged: (value) => setState(() => _categoryId = value),
      titleController: _titleController,
      authorController: _authorController,
      publisherController: _publisherController,
      yearController: _yearController,
      isbnController: _isbnController,
      stockController: _stockController,
      onPickCover: _pickCover,
      selectedCover: _cover,
      existingCoverUrl: widget.book?.coverUrl,
      isSaving: _isSaving,
      onSave: _save,
    );
  }
}
