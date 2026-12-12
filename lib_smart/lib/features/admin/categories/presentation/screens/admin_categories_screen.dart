import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/admin/categories/presentation/widgets/category_form_dialog.dart';
import 'package:lib_smart/features/admin/categories/providers/admin_categories_provider.dart';
import 'package:lib_smart/features/admin/shared/data/models/admin_category_model.dart';
import 'package:lib_smart/features/admin/shared/widgets/confirmation_dialog.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';

class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  Future<void> _editCategory(
    BuildContext context,
    WidgetRef ref,
    AdminCategoryModel? category,
  ) async {
    final form = await showDialog<AdminCategoryFormData>(
      context: context,
      builder: (context) => CategoryFormDialog(category: category),
    );
    if (form == null || !context.mounted) {
      return;
    }
    try {
      await ref
          .read(adminCategoriesProvider.notifier)
          .save(
            id: category?.id,
            name: form.name,
            description: form.description,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kategori berhasil disimpan.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        _showError(context, error, 'Kategori belum dapat disimpan.');
      }
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    AdminCategoryModel category,
  ) async {
    final confirmed = await confirmAdminAction(
      context,
      title: 'Hapus kategori?',
      message: 'Kategori "${category.name}" akan dihapus.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await ref.read(adminCategoriesProvider.notifier).delete(category.id);
    } catch (error) {
      if (context.mounted) {
        _showError(context, error, 'Kategori belum dapat dihapus.');
      }
    }
  }

  void _showError(BuildContext context, Object error, String fallback) {
    final message = error is ApiException ? error.message : fallback;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(adminCategoriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editCategory(context, ref, null),
        icon: const Icon(Icons.add),
        label: const Text('Kategori'),
      ),
      body: ResponsiveBody(
        child: AnimatedContent(
          stateKey: categories.isLoading
              ? 'loading'
              : categories.hasError
              ? 'error'
              : 'data',
          child: categories.when(
            loading: () => const SkeletonList(),
            error: (error, stackTrace) => ErrorView(
              message: error is ApiException
                  ? error.message
                  : 'Kategori belum dapat dimuat.',
              onRetry: () => ref.invalidate(adminCategoriesProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return const EmptyView(message: 'Belum ada kategori.');
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  vertical: AppTheme.spacingMedium,
                ),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppTheme.spacingSmall),
                itemBuilder: (context, index) {
                  final category = items[index];
                  return Card(
                    child: ListTile(
                      title: Text(category.name),
                      subtitle: category.description == null
                          ? null
                          : Text(category.description!),
                      trailing: Wrap(
                        children: [
                          IconButton(
                            tooltip: 'Edit kategori',
                            onPressed: () =>
                                _editCategory(context, ref, category),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Hapus kategori',
                            onPressed: () =>
                                _deleteCategory(context, ref, category),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
